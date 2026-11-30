' gpu-proxy-watch.vbs - 静默启动 GPUVM 代理监控脚本 (隐藏窗口模式 0)
' 计划任务执行 wscript.exe 此文件, 窗口模式 0 = 完全隐藏, 不闪框
CreateObject("Wscript.Shell").Run """C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe"" -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File ""C:\Users\gpuvm\gpu-proxy-watch.ps1"" -Loop", 0, False
