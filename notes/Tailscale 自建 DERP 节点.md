- [前言](#前言)
- [核心概念](#核心概念)
- [部署步骤](#部署步骤)
  - [1. 安装 Tailscale](#1-安装-tailscale)
  - [2. 安装 Go 并编译 derper](#2-安装-go-并编译-derper)
  - [3. 配置证书软链接](#3-配置证书软链接)
  - [4. 创建 systemd 服务](#4-创建-systemd-服务)
  - [5. 配置证书续期钩子](#5-配置证书续期钩子)
  - [6. 配置 ACL derpMap](#6-配置-acl-derpmap)
  - [7. 验证部署](#7-验证部署)
- [踩坑记录](#踩坑记录)

# 前言

在已有云服务器上自建 Tailscale DERP 中继节点，仅供个人 Tailnet 使用，缓解官方节点延迟高的问题（官方节点延迟 77-370ms，自建后 15ms）。

**适用场景**：
- 已有云服务器（阿里云/腾讯云等，有公网 IP）
- 已在使用 Tailscale 官方控制面（不用 Headscale）
- 想保留官方节点，只增加一个私有中继

# 核心概念

**DERP 是什么**：
- Tailscale 的中继服务器，当设备间无法直连时通过 DERP 转发流量
- 默认使用官方节点（全球 20+ 个），延迟从香港 77ms 到孟买 370ms 不等
- 自建后可作为"最快节点"，同区域延迟可降至 15ms 左右

**关键参数**：
- `-verify-clients`：仅允许本人 Tailnet 设备连接（防公网滥用）
- `-certmode manual`：手动管理证书（复用现有证书）
- `-stun`：启用 STUN 服务（UDP 3478，用于 NAT 探测）
- `-http-port -1`：禁用 80 端口 HTTP 服务（避免与 nginx 冲突）

**端口需求**：
- TCP 9443：DERP over HTTPS（自定义，避开 8443 冲突）
- UDP 3478：STUN（标准端口）

---

# 部署步骤

## 1. 安装 Tailscale

```bash
# 添加官方仓库（CentOS/RHEL/Alibaba Cloud Linux）
dnf config-manager --add-repo https://pkgs.tailscale.com/stable/centos/8/tailscale.repo
dnf install -y tailscale

# 启动并登录
systemctl enable --now tailscaled
tailscale up
```

**坑点 1**：`tailscale.com/install.sh` 安装脚本在国内服务器可能超时，直接用包管理器安装更稳。

登录后会得到一个 `https://login.tailscale.com/a/xxxxx` 链接，浏览器访问并授权。建议改名方便识别：

```bash
tailscale set --hostname ecs-derp
```

**坑点 2**：如果服务器 DNS 被 MagicDNS 覆盖导致解析失败，需要禁用：

```bash
# 让这台机器忽略 Tailscale 下发的 DNS 配置，继续用系统 DNS
tailscale set --accept-dns=false

# 验证 /etc/resolv.conf 已恢复系统 DNS
cat /etc/resolv.conf
```

MagicDNS 会把 `/etc/resolv.conf` 改成 `100.100.100.100`，但上游 DNS 超时会导致所有域名解析失败。`--accept-dns=false` 只影响当前机器，不影响其他设备。

## 2. 安装 Go 并编译 derper

```bash
# 安装 Go（Alibaba Cloud Linux）
dnf install -y golang

# 编译 derper（必须与 tailscaled 同版本）
export GOPROXY=https://goproxy.cn,direct GOTOOLCHAIN=auto
go install tailscale.com/cmd/derper@v1.104.7

# 验证
ls -lh /root/go/bin/derper  # 约 25MB
```

**坑点 3**：国内服务器需要配置 Go 代理 `GOPROXY=https://goproxy.cn,direct`，否则拉取依赖会超时。

**坑点 4**：`-verify-clients` 要求 derper 和 tailscaled 从同一 git revision 编译，否则验证会失败（报 `not authorized`）。用 `tailscale version` 查看当前版本，编译 derper 时指定相同 tag。

**坑点 5**：如果 Go 版本低于 derper 要求（如 Go 1.26 编译 v1.104.7），需要设置 `GOTOOLCHAIN=auto` 让 Go 自动下载合适版本。

## 3. 配置证书软链接

derper 在 `manual` 模式下从指定目录读取证书，文件命名为 `<hostname>.crt` 和 `<hostname>.key`。

```bash
# 创建证书目录
mkdir -p /etc/derper/certs

# 软链接现有证书（假设已有 nginx 证书）
ln -sf /etc/nginx/ssl/your-domain.com.pem /etc/derper/certs/your-domain.com.crt
ln -sf /etc/nginx/ssl/your-domain.com.key /etc/derper/certs/your-domain.com.key

# 验证
ls -lh /etc/derper/certs/
```

**坑点 6**：derper 期望 `.crt`/`.key` 后缀，而 nginx/acme.sh 常用 `.pem`。用软链接映射，不要复制文件（否则续期后不同步）。

**坑点 7**：`manual` 模式下即使端口非 443 也走 HTTPS（源码 `derper.go:200`：`serveTLS := tsweb.IsProd443(*addr) || *certMode == "manual"`），逻辑成立。

## 4. 创建 systemd 服务

```bash
cat > /etc/systemd/system/derper.service << 'EOF'
[Unit]
Description=Tailscale DERP Server
After=network.target tailscaled.service
Requires=tailscaled.service

[Service]
Type=simple
ExecStart=/root/go/bin/derper \
  -http-port -1 \
  -a :9443 \
  -hostname your-domain.com \
  -certmode manual \
  -certdir /etc/derper/certs \
  -verify-clients \
  -stun
Restart=on-failure
RestartSec=5
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now derper
```

**坑点 8（重要）**：derper 默认会在 80 端口启动 HTTP 服务（用于 ACME challenge），如果 nginx 已占用 80 端口，derper 会启动失败（报 `bind: address already in use`）。必须加 `-http-port -1` 禁用。

**坑点 9**：`-verify-clients` 是**单横线**，不是 `--verify-clients`（官方源码如此，双横线会报 unknown flag）。

验证启动：

```bash
systemctl status derper
ss -tlnp | grep 9443   # TCP 监听
ss -ulnp | grep 3478   # UDP 监听
```

## 5. 配置证书续期钩子

derper 启动时把证书读进内存，续期后磁盘证书换了但 derper 不会自动重载，需要重启。

```bash
# 假设用 acme.sh 管理证书
acme.sh --install-cert -d your-domain.com \
  --fullchain-file /etc/nginx/ssl/your-domain.com.pem \
  --key-file /etc/nginx/ssl/your-domain.com.key \
  --reloadcmd 'systemctl restart derper'
```

**坑点 10**：软链接不会因为续期而失效（acme.sh 原地原子替换，软链指向路径而非 inode），但 derper 需要重启才能加载新证书。`--reloadcmd` 会在每次续期后自动执行。

## 6. 配置 ACL derpMap

访问 [Tailscale 管理面板 - ACLs](https://login.tailscale.com/admin/acls)，在 JSON 顶层（与 `"acls"` 同级）添加：

```json
"derpMap": {
  "Regions": {
    "900": {
      "RegionID": 900,
      "RegionCode": "my-derp",
      "RegionName": "My ECS DERP",
      "Nodes": [
        {
          "Name": "ecs-derp",
          "RegionID": "900",
          "HostName": "your-domain.com",
          "DERPPort": 9443,
          "STUNPort": 3478,
          "IPv4": "YOUR_SERVER_IP"
        }
      ]
    }
  }
}
```

**说明**：
- `RegionID: 900`：自定义区域 ID，避开官方的 1-8
- `DERPPort: 9443`：DERP 服务端口
- `STUNPort: 3478`：STUN 服务端口
- 保存后 Tailscale 会自动合并官方 DERP 和自定义 DERP
- 客户端会自动选择延迟最低的节点

## 7. 验证部署

```bash
# 在任意 Tailnet 设备上运行
tailscale netcheck

# 期望输出包含
# * DERP latency:
#   - my-derp: 15ms  (My ECS DERP)
```

或者直接测试连接：

```bash
tailscale debug derp 900
```

返回 `"Successfully established a DERP connection"` 表示成功。

---

# 踩坑记录

| 坑点 | 现象 | 解决方案 |
|------|------|----------|
| 端口冲突 | derper 启动失败 `bind: address already in use` | 检查 8443/80 端口占用，改用 9443 + `-http-port -1` |
| MagicDNS 覆盖 | 所有域名解析超时 | `tailscale set --accept-dns=false` 恢复系统 DNS |
| 阿里云内部 DNS 超时 | `getent hosts` 超时 | 手动配置 `/etc/resolv.conf` 为 `223.5.5.5` |
| 版本不匹配 | `-verify-clients` 报 `not authorized` | derper 和 tailscaled 必须同版本编译 |
| 证书命名错误 | TLS 握手失败 `cert mismatch` | manual 模式需要 `<hostname>.crt`/`.key` 命名 |
| 缺少 SNI | `cert mismatch with hostname: ""` | 客户端必须用域名连接，不能用 IP |
| UDP 3478 未开放 | STUN 无响应，延迟测不出 | 阿里云安全组单独开放 UDP 3478 入站 |
| Go 版本低 | 编译失败 `requires go >= x.x.x` | 设置 `GOTOOLCHAIN=auto` 自动下载 |
| 国内拉取超时 | `go install` 卡住 | 配置 `GOPROXY=https://goproxy.cn,direct` |

---

**最后更新**：2026-12-02
