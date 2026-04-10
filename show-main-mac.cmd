@echo off
setlocal

powershell -NoProfile -Command "$adapter = Get-NetAdapter -Physical | Where-Object Status -eq Up | Sort-Object ifIndex | Select-Object -First 1; if ($adapter) { Write-Host ('Main MAC Address: ' + $adapter.MacAddress); exit 0 }; Write-Host 'No active physical network adapter was found.'; exit 1"
set "SCRIPT_EXIT_CODE=%ERRORLEVEL%"
pause
exit /b %SCRIPT_EXIT_CODE%