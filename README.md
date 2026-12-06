# Bare-Bone Realtek ALC257 + Intel SST Audio Driver

A stripped-down, bloat-free audio driver package for **LOQ 15IAX9 - Type 83GS** laptops using the **Realtek ALC257** codec and **Intel Smart Sound Technology (SST)** controller.

## Source
* Extracted from Lenovo's **Realtek Audio Driver for Windows 11 (64-bit) - LOQ 15IRX9 / 15IAX9**, version **6.0.9879.1_SST12181_AISPeech1.4.2.55**, released **31 Dec 2025**, [**link**](https://download.lenovo.com/consumer/mobiles/ttl30h7f9vrewgf0.exe).
* **SHA256:** `d91489ac72135a3be61252ef8ad7440a924e9d04079e72ebec13994456440d3a`

## Rollback
If you end up with no sound, you can run Lenovo's [**official driver**](https://download.lenovo.com/consumer/mobiles/ttl30h7f9vrewgf0.exe) to get the full stock driver back.

**Note:** Intel LOQ models only, AMD models do not use Intel SST.

---

## Why This Exists

* **Eliminates the Shutdown Pop:** Microsoft's High Definition Driver `HdAudio.sys` lacks Realtek's proprietary shutdown (S5) depop/clamp sequences, causing a sharp metallic pop in sensitive IEMs when the motherboard cuts power. This package uses Realtek's native kernel driver (`RTKVHD64.sys`) to clamp the output cleanly on shutdown.
* **100% Raw Audio & Mic:** Strips out all OEM DSP processing, audio enhancements, and background services so you get a flat, uncolored signal (ideal for Equalizer APO) and raw microphone array input.
* **BIOS-Compatible Bus:** Because the Lenovo LOQ BIOS locks the Intel audio controller into SST mode (`CC_0401`), Microsoft's High Definition Audio Bus `HDAudBus.sys` fails with Code 10. This package includes only the bare minimum Intel SST Bus and OED drivers required to initialize the codec.

---

## Tested Hardware

| Component | Details / Hardware ID |
| :--- | :--- |
| **Laptop Model** | `LOQ 15IAX9 - Type 83GS` |
| **Audio Controller** | `PCI\VEN_8086&DEV_7AD0&SUBSYS_380817AA&REV_11` |
| **Audio Codec** | Realtek ALC257 (`INTELAUDIO\FUNC_01&VEN_10EC&DEV_0257&SUBSYS_17AA3CB2`) |
| **OS** | Windows 11 Pro (x64) |

---

## Package Contents

### Stripped Out (Zero Bloat)
* ❌ Nahimic / A-Volute APO & Services
* ❌ AISpeech APO & Voice Services
* ❌ Realtek APO (`RltkAPOU64.dll`) & Audio Console (HSA)
* ❌ Realtek Background Services (`RtkAudUService64.exe`)
* ❌ OEM Extension INFs (`ExtRtk`) & Unused SST Sub-Drivers

### Included (Bare-Bone Stack)
* `Intel_SST\IntcAudioBus.inf` — Intel SST Bus driver (`10.29.0.12181`)
* `Intel_SST\IntcOED.inf` — Intel SST OED driver & required firmware/topology dependencies
* `Realtek_Codec\HDXLVSST.inf` — Bare Realtek ALC257 kernel driver (`RTKVHD64.sys`, `Codec_9879.1`)
* `install.bat` — Portable script, self-elevating installer built on `pnputil`

---

## What `install.bat` does
```bat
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
```

---

## Installation

*(Tip: Disconnect from Wi-Fi/Ethernet before starting so Windows Update doesn't silently reinstall the bloated drivers on reboot.)*

1. Use [DDU (Display Driver Uninstaller)](https://www.guru3d.com/download/display-driver-uninstaller-download/) to uninstall your Realtek audio drivers.
2. Reboot.
3. Carefully remove these Intel SST drivers using [RAPR (DriverStore Explorer)](https://github.com/lostindark/DriverStoreExplorer) (check **Force Deletion** if needed):
   * `intcoed_oemlibpath.inf`
   * `intcaudiobus.inf`
   * `intcoed.inf`
   * `detectionverificationdrv.inf`
4. Reboot.
5. Download the repository [**code as .zip**](https://github.com/88Heker88/Realtek-ALC257-Audio-Driver/archive/refs/heads/main.zip) or from [**Releases**](https://github.com/88Heker88/Realtek-ALC257-Audio-Driver/releases/latest).
6. Extract the `.zip` file anywhere on your PC.
7. Double-click `install.bat` and accept the Administrator (UAC) prompt.
8. Wait for all three `.inf` packages to report **"Driver package added successfully"**.
9. Reboot.
10. Enjoy raw audio!

---

## Post-Install Recommendations

* **Verify Clean Install:** Open **Device Manager** and confirm **Realtek(R) Audio** appears under *Sound, video and game controllers*, and no Nahimic, AISpeech, or Realtek APO entries appear under *Software components*.
* **Equalizer APO:** Open Equalizer APO Configurator and attach it to your **Realtek(R) Audio** playback device (use **Install as SFX/EFX** under Troubleshooting options if needed).
* **Block Windows Update Bloat (Windows 11 Pro):** To stop Windows Update from silently reinstalling Nahimic or OEM extensions:
  1. Press `Win + R`, type `gpedit.msc`, and press Enter.
  2. Navigate to `Computer Configuration → Administrative Templates → Windows Components → Windows Update → Manage updates offered from Windows Update`.
  3. Set **Do not include drivers with Windows Updates** to **Enabled**.

---

## License & Disclaimer

The `install.bat` script and documentation in this repository are licensed under the **MIT License**. 

All driver binaries (`RTKVHD64.sys`, `IntcAudioBus.sys`, `IntcOED.sys`) and associated firmware files belong to their respective copyright holders (**Realtek Semiconductor Corp.**, **Intel Corporation**, and **Lenovo**) and are not covered by this license. This repository is maintained strictly for personal backup and troubleshooting purposes—use at your own risk.
