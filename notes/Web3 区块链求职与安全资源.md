- [写在前面](#写在前面)
- [华语开发者社区与黑客松](#华语开发者社区与黑客松)
- [求职与外包渠道](#求职与外包渠道)
- [安全审计竞赛与赏金](#安全审计竞赛与赏金)
- [开发与安全学习资源](#开发与安全学习资源)
  - [系统化课程](#系统化课程)
  - [语法速通](#语法速通)
  - [实战靶场](#实战靶场)
  - [链下后端与公链底层](#链下后端与公链底层)
- [我打算走的路线](#我打算走的路线)

# 写在前面

给自己梳理的一份 Web3 / 区块链方向（偏非前端、硬核研发与安全）的资源清单，顺带把东八区远程偏好考虑进去。内容以华语社区、招聘渠道、竞赛平台、免费教程为主，都是可以直接打开官网用的，先存档在这里，后面边用边补充。

**我的筛选标准**：
- 不看学历、不以简历为第一门槛的优先（安全竞赛、赏金这类纯凭技术变现的）
- 支持远程、且对亚太 / 中文时区友好的优先
- 教程全部免费开源，不买培训班

---

# 华语开发者社区与黑客松

转型期混社区攒作品、找组队、拿 Grant，优先泡这几个：

| 平台 | 网址 | 定位 |
| --- | --- | --- |
| **DoraHacks** | https://dorahacks.io | 起源国内的全球黑客松与 BUIDL 资助平台，常年办各大公链线上黑客松和 Grant，中文生态活跃，适合刷实战作品和拿赛道奖 |
| **OpenBuild** | https://openbuild.xyz | 华语 Web3 开源社区，侧重帮 Web2 开发者转型，提供免费训练营、线上黑客松、技术悬赏和合作团队内推 |
| **登链社区** | https://learnblockchain.cn | 国内老牌区块链技术问答与教程社区，大量中文 Solidity / Rust / 底层原理资料，也有悬赏、组队和研发岗位信息 |
| **电鸭社区** | https://eleduck.com | 老牌远程工作社区，纯中文环境，常有出海团队发兼职外包、短期合约、全职远程后端 |
| **LXDAO** | https://lxdao.io | 华语 Web3 开源与公共物品开发者 DAO，聚焦开源工具研发、技术布道、黑客松组队和贡献激励 |
| **Rebase 社区** | https://rebase.network | 中文开发者技术与 Web3 开源交流社区，常办线上/线下技术分享与黑客松协作 |

---

# 求职与外包渠道

| 平台 | 网址 | 特点 | 东八区远程适配 |
| --- | --- | --- | --- |
| **DeJob** | https://dejob.top | 面向亚太与华语市场的 Web3 招聘及任务众包，交易所、钱包、出海团队岗位较多 | 高（主力就是亚太团队，可直接筛 Remote） |
| **Sailonchain** | https://sailonchain.com | 加密行业招聘板，技术栈细分清晰（Solidity / DeFi / Rust），偏协议层与核心工程岗 | 高（有 `Remote APAC` 分类可过滤） |
| **Web3.career** | https://web3.career | 体量较大的 Web3 招聘站，含智能合约、基础设施（Go/Rust）、钱包架构，多数标年薪区间 | 中高（需手动勾 Remote + 搜 Asia/APAC） |
| **Remote3** | https://remote3.co | 只收录全远程（Fully Remote）的 Web3 职位，DeFi / 公链研发岗占比高 | 中高（全球远程为主，按 Asia 时区过滤） |
| **Foresight News 招聘** | https://foresightnews.pro/job | 华语加密媒体招聘频道，聚合新加坡、香港背景项目方及出海团队远程岗位 | 高（可筛中文招聘 + 远程） |
| **HackQuest** | https://www.hackquest.io | 总部新加坡的 Web3 开发者教育与黑客松平台，提供免费公链课程、链上认证及亚太区黑客松/共学营 | 高（亚太区为主，中文友好） |

---

# 安全审计竞赛与赏金

如果想走合约安全 / 底层研究这条路，这类平台不看简历学历，直接凭漏洞报告拿奖金（USDC/美金），战绩也是安全公司（慢雾、BlockSec、CertiK 等）和交易所挖人的参考依据。

| 平台 | 网址 | 机制 |
| --- | --- | --- |
| **Sherlock** | https://sherlock.xyz | 公开审计竞赛。项目方给奖池，审计员在限定时间内审代码找 Bug，按严重程度瓜分。对新人相对友好 |
| **Immunefi** | https://immunefi.com | Web3 漏洞赏金平台，针对已上线主网的协议做持续白帽测试，按有效漏洞付费。适合有经验后冲高额单笔 |
| **Cantina** | https://cantina.xyz | 集竞赛、赏金、独立研究员招募于一体，不少以太坊 / L2 协议在此发竞赛，表现好可能拿到独立审计派遣 |
| **CodeHawks** | https://codehawks.com | Cyfrin 推出的审计竞赛平台，有面向新手的「First Flights」练习赛，适合刷完 Foundry 后打第一场实战 |

> 另外早期很有名的 **Code4rena**（code4rena.com）近年活跃度下降，新人可以把精力优先放在 Sherlock、CodeHawks、Cantina 上，具体现状以官网为准。

---

# 开发与安全学习资源

以下基本都是免费开源，海外一线工程师常用的教材，不需要花钱报班。

## 系统化课程

- **Cyfrin Updraft** — https://updraft.cyfrin.io
  目前比较全面、现代的免费智能合约与安全课程平台。建议直接从 **Foundry Fundamentals**（现代合约开发测试框架）和 **Solidity Smart Contract Development** 入手，覆盖 ERC 标准、DeFi 机制、模糊测试（Fuzzing）和常见漏洞攻防，配套 GitHub 代码库。

- **以太坊官方开发者文档** — https://ethereum.org/developers
  最权威的底层原理参考。用来深入理解 EVM 执行原理、Gas 计费、账户模型、共识层与数据索引架构。

## 语法速通

- **CryptoZombies** — https://cryptozombies.io
  交互式浏览器写代码通关游戏，支持中文。花一个周末能摸清 Solidity 的状态变量、Mapping、Event 和合约继承。

## 实战靶场

- **The Ethernaut**（OpenZeppelin）— https://ethernaut.openzeppelin.com
  经典合约安全闯关，每一关都是一个有漏洞的真实合约场景，需要写攻击合约把资金「黑」出来。

- **Damn Vulnerable DeFi** — https://damnvulnerabledefi.xyz
  进阶 DeFi 漏洞靶场，涵盖闪电贷操纵、预言机攻击、ERC-4626 金库舍入误差、治理攻击等协议级漏洞，全程在本地用 Foundry 写攻击脚本通关。GitHub：https://github.com/theredguild/damn-vulnerable-defi 。通关记录可以直接当作品集。

## 链下后端与公链底层

- **Solana 官方开发者课程** — https://solana.com/developers
  想用 Rust 做高性能公链合约或链下索引服务，直接看官方 Anchor 框架指南和实战训练营。

- **Foundry Book** — https://book.getfoundry.sh
  合约工程化的工具书，查 `forge`（测试部署）、`cast`（命令行链上交互）、`anvil`（本地分叉主网）的高级用法。

---

# 我打算走的路线

1. 先刷 **updraft.cyfrin.io** 的 Solidity + Foundry，代码同步推到自己的 GitHub；
2. 克隆 **damn-vulnerable-defi**，本地通关前 10 关，把解题思路写成技术笔记；
3. 在 **DoraHacks** / **OpenBuild** 混几场黑客松攒实战作品和 Grant 记录；
4. 注册 **codehawks** 或 **sherlock** 打一次公开审计赛，攒实战记录；
5. 带着仓库链接去 **dejob.top** 和 **sailonchain.com**（选 Remote APAC）投智能合约 / 区块链后端岗。

---

**最后更新**：2026-12-03
