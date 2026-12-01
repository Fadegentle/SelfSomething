# gpu-proxy-watch.ps1 - GPUVM 内轮询宿主机代理(sing-box 172.24.144.1:20122), 同步 Windows 系统代理
#
# 正确实现: 修改 HKCU\...\Internet Settings 注册表(ProxyEnable/ProxyServer) + InternetSetOption
#           广播设置变更。不用环境变量(已启动的 GUI 进程不读环境块)。
# 检测: TCP 端口 + 经代理请求外网探测端点(多端点任一通即可, 防单端点抖动)。
#       连续 2 次 HTTP 失败才判定出口不可用(去抖), 避免瞬时抖动误关系统代理。
#
# 用法: 无参=单次同步; -Loop=常驻轮询(计划任务用, 默认每5秒); -Interval 秒;
#       -Proxy host:port; -NoHttpCheck 跳过 HTTP 出口检测

param(
  [switch]$Loop,
  [int]$Interval = 5,
  [string]$Proxy = '172.24.144.1:20122',
  [switch]$NoHttpCheck
)

$RegPath  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
$HostIP   = ($Proxy -split ':')[0]
$Port     = ($Proxy -split ':')[-1]
$ProxyUri = "http://$Proxy"

if (-not ('WinInet.Native' -as [type])) {
  Add-Type -Namespace WinInet -Name Native -MemberDefinition @'
[DllImport("wininet.dll", SetLastError = true, CharSet = CharSet.Auto)]
public static extern bool InternetSetOption(IntPtr hInternet, int dwOption, IntPtr lpBuffer, int dwBufferLength);
'@
}

$script:HttpFailCount = 0

function Test-HttpProxy {
  $urls = @('http://www.gstatic.com/generate_204','http://www.msftconnecttest.com/connecttest.txt','http://cp.cloudflare.com/')
  foreach ($u in $urls) {
    try {
      Invoke-WebRequest -Uri $u -Proxy $ProxyUri -TimeoutSec 4 -UseBasicParsing -ErrorAction Stop | Out-Null
      return $true
    } catch { }
  }
  return $false
}

function Test-ProxyAlive {
  if (-not (Test-NetConnection -ComputerName $HostIP -Port $Port -InformationLevel Quiet -WarningAction SilentlyContinue)) {
    $script:HttpFailCount = 0
    return $false
  }
  if ($NoHttpCheck) { return $true }
  if (Test-HttpProxy) { $script:HttpFailCount = 0; return $true }
  $script:HttpFailCount++
  return ($script:HttpFailCount -lt 2)   # 首次失败仍判可用(去抖), 连续2次才判不可用
}

function Set-SysProxy {
  param([bool]$Enable)
  if ($Enable) {
    Set-ItemProperty -Path $RegPath -Name ProxyEnable -Value 1 -Type DWord
    Set-ItemProperty -Path $RegPath -Name ProxyServer -Value $Proxy -Type String
  } else {
    Set-ItemProperty -Path $RegPath -Name ProxyEnable -Value 0 -Type DWord
  }
  # 广播: INTERNET_OPTION_SETTINGS_CHANGED(39) + INTERNET_OPTION_REFRESH(37)
  [WinInet.Native]::InternetSetOption([IntPtr]::Zero, 39, [IntPtr]::Zero, 0) | Out-Null
  [WinInet.Native]::InternetSetOption([IntPtr]::Zero, 37, [IntPtr]::Zero, 0) | Out-Null
}

function Sync {
  $stamp = [DateTime]::Now.ToString('HH:mm:ss')
  $alive = Test-ProxyAlive
  $cur   = (Get-ItemProperty -Path $RegPath -Name ProxyEnable -ErrorAction SilentlyContinue).ProxyEnable
  if ($alive -and $cur -ne 1) {
    Set-SysProxy -Enable $true
    Write-Host "[$stamp] 宿主机代理可用 -> 启用系统代理 $Proxy"
  } elseif (-not $alive -and $cur -eq 1) {
    Set-SysProxy -Enable $false
    Write-Host "[$stamp] 宿主机代理不可用 -> 关闭系统代理"
  } else {
    Write-Host "[$stamp] 系统代理状态无变化 (ProxyEnable=$cur)"
  }
}

if ($Loop) {
  Write-Host "轮询开始: $ProxyUri 每 ${Interval}s (Ctrl+C 停止)"
  while ($true) { Sync; Start-Sleep -Seconds $Interval }
} else {
  Sync
}


