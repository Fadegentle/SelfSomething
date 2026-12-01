# gpu.ps1 - PowerShell Direct 便捷入口，进入 GPUVM
# 用法:
#   .\gpu.ps1 whoami                       # 在 GPUVM 内执行单条命令
#   .\gpu.ps1 "Get-Process | Select -First 5"   # 执行一段脚本
#   .\gpu.ps1                               # 不带参数则进入交互式会话(需要支持交互的终端)

param(
  [string]$VM = 'GPUVM',        # Hyper-V 虚拟机名
  [string]$User = 'gpuvm',      # guest 本地账户(空密码)
  # 必须显式 Position=0, 否则位置参数按声明顺序错绑到 $VM
  [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
  [string[]]$Command
)

$sec  = New-Object System.Security.SecureString
$cred = New-Object System.Management.Automation.PSCredential($User, $sec)

if ($Command) {
  $sb = [ScriptBlock]::Create($Command -join ' ')
  Invoke-Command -VMName $VM -Credential $cred -ScriptBlock $sb
} else {
  Enter-PSSession -VMName $VM -Credential $cred
}
