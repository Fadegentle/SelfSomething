# gpu.ps1 - PowerShell Direct 便捷入口，进入 GPUVM
# 用法:
#   .\gpu.ps1 whoami                       # 在 GPUVM 内执行单条命令
#   .\gpu.ps1 "Get-Process | Select -First 5"   # 执行一段脚本
#   .\gpu.ps1                               # 不带参数则进入交互式会话(需要支持交互的终端)

param(
  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$Command
)

$sec = New-Object System.Security.SecureString
$cred = New-Object System.Management.Automation.PSCredential('GPUVM', $sec)

if ($Command) {
  $sb = [ScriptBlock]::Create($Command -join ' ')
  Invoke-Command -VMName GPUVM -Credential $cred -ScriptBlock $sb
} else {
  Enter-PSSession -VMName GPUVM -Credential $cred
}
