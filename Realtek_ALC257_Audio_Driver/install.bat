@echo off
setlocal

:: Auto-elevate to Administrator if not already running as admin
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:: Switch to the script's own directory
cd /d "%~dp0"

echo Installing Intel SST Bus...
pnputil /add-driver "Intel_SST\IntcAudioBus.inf" /install

echo.
echo Installing Intel SST OED...
pnputil /add-driver "Intel_SST\IntcOED.inf" /install

echo.
echo Installing Bare Realtek ALC257 Codec...
pnputil /add-driver "Realtek_Codec\HDXLVSST.inf" /install

echo.
echo Done! Reboot your PC to apply the drivers.
pause