tzutil /s "Azerbaijan Standard Time"
reg add "HKCU\Control Panel\International" /v sShortTime /t REG_SZ /d "HH:mm" /f
reg add "HKCU\Control Panel\International" /v sTimeFormat /t REG_SZ /d "HH:mm:ss" /f
reg copy "HKCU\Control Panel\International" "HKU\.DEFAULT\Control Panel\International" /s /f
taskkill /f /im explorer.exe && start explorer.exe

