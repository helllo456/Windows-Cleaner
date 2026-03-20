@echo off

REM Run as Admin (Thank you, HoneCTRL)
reg add HKLM /F >nul 2>&1
if %errorlevel% neq 0 start "" /wait /I /min powershell -NoProfile -Command start -verb runas "'%~s0'" && exit /b

echo Starting system cleanup, Created by Gom.
TIMEOUT /t 3

cls
REM Delete various temporary files from the system drive
title 1 Deleting temporary files from system drive...
del /f /s /q %systemdrive%\*.tmp
del /f /s /q %systemdrive%\*.%tmp%
del /f /s /q %systemdrive%\*_mp
del /f /s /q %systemdrive%\*.log
del /f /s /q %systemdrive%\*.gid
del /f /s /q %systemdrive%\*.chk
del /f /s /q %systemdrive%\*.old
del /f /s /q %systemdrive%\recycled\*.*

cls
REM Delete various temporary files from the Windows directory
title 2 Deleting temporary files from Windows directory...
del /f /s /q %windir%\*.bak
del /f /s /q %windir%\prefetch\*.* 
rd /s /q %windir%\temp 
md %windir%\temp

cls
REM Stop Windows Update service, delete downloaded updates, and restart the service
REM It should be automatically detects WIndows Update services enabled or not. if its enabled, it should be disabled temporary, cleaning temp files that used for windows updates, and re-enable.
title 3 Cleaning up Windows Update files...
sc query wuauserv | find "RUNNING" >nul
if %errorlevel%==0 (
    net stop wuauserv
	del /f /s /q %windir%\SoftwareDistribution\Download\*.*
	net start wuauserv
) else (
	del /f /s /q %windir%\SoftwareDistribution\Download\*.*
)

cls
REM Clear user-specific temporary files
title 4 Deleting user-specific temporary files...
del /f /s /q "%USERPROFILE%\AppData\Local\Temp\*"

cls
REM Clear temporary internet files
title 5 Deleting temporary internet files...
rd /s /q "%LocalAppData%\Microsoft\Windows\INetCache"

cls
REM Clear system temporary files
title 6 Deleting system temporary files...
del /q /s %temp%\*

cls
REM Clear devices that inactive for a while.
title 7 Clearing inactivation devices...
curl -g -L -# -o "%temp%\DeviceCleanupCmd.zip" "https://www.uwe-sieber.de/files/DeviceCleanupCmd.zip"
powershell -NoProfile Expand-Archive '%temp%\DeviceCleanupCmd.zip' -DestinationPath '%temp%\DeviceCleanupCmd\'
del /f /q "%temp%\DeviceCleanupCmd.zip"
cd "%temp%\DeviceCleanupCmd\x64"
DeviceCleanupCmd.exe *
rmdir /s /q "%temp%\DeviceCleanupCmd\"

cls
REM Clear malwares
title 8 Deleting malwares...
curl -g -L -# -o "%temp%\AdwCleaner.exe" "https://adwcleaner.malwarebytes.com/adwcleaner?channel=release"
cd %temp%
AdwCleaner.exe /eula /clean /noreboot

cls
REM Cleanup complete message
title System cleanup is complete!
echo System cleanup is complete!
TIMEOUT /T 15