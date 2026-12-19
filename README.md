# Quill & Quartz

[![Buy me a coffee](https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?style=for-the-badge&logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/clmaddox)

Quill & Quartz brings the charm of a handwritten journal to your wrist, with flowing cursive and a subtle graph-paper backdrop.

Quill & Quartz shows the next sunrise or sunset, date, weather, time, step progress, two activity readings, Bluetooth, notifications, and battery level.

| Day mode | Night mode |
| :---: | :---: |
| <img src="screenshots/day.png" alt="Quill & Quartz with blue cursive time on light graph paper" width="240"> | <img src="screenshots/night.png" alt="Quill & Quartz with white cursive time on dark graph paper" width="240"> |

*Watch face previews with sample readings.*

## Compatibility

The watch face supports 25 Garmin device profiles, including the Forerunner 255, 255 Music, 945 LTE, and 955, plus selected fēnix 6, fēnix 7, MARQ, quatix, tactix, and Enduro models. See the [tested profiles](COMPATIBILITY.md) for exact variants.

## Install

Open [Quill & Quartz in Connect IQ](https://apps.garmin.com/apps/9fdd1cea-d967-4262-9e74-2f93ca4f5a1c) and select your watch. Garmin delivers the build for your device. Check the listing’s Compatible Devices tab for current availability.

### Manual installation for the Forerunner 945 LTE only

The prebuilt download below targets the 945 LTE. For other models, use Connect IQ or compile for your own device.

1. [Download DBScript.prg](downloads/DBScript.prg?raw=true) to your computer.
2. Connect the watch by USB and open its internal storage. On macOS, use an MTP file transfer app.
3. Copy `DBScript.prg` into `GARMIN/APPS`. To update Quill & Quartz, replace the existing file with the same name.
4. Disconnect the watch. From the clock, hold **UP**, select **Watch Face**, scroll to **Quill and Quartz**, and choose **Apply**.

## Customize

In the watch face menu, select **Quill and Quartz** and open its settings.

| Setting | Options |
| --- | --- |
| Theme | Automatic switches to dark at sunset and light at sunrise. You can also choose Light or Dark. |
| Left field | Heart rate by default. Choose any reading below or turn it off. |
| Right field | Stress by default. The same choices are available on both sides. |
| Time color | Follow theme, choose a preset, or select Custom hex and enter six digits such as `E46649`. Only the main digits and colon change. |

Each field supports heart rate, stress, Body Battery, calories, distance, floors climbed, and intensity minutes. Distance follows the watch’s miles or kilometers setting.

Quill & Quartz maps custom colors to the nearest shade in its 64-color palette. If you use Automatic, pick a shade that works on both backgrounds.

## Build from source

On macOS, install the Garmin Connect IQ SDK, the desired device profiles, and Node.js. Place your developer key at `local.der` in the repository root. Set `CIQ_SDK` to the SDK directory if you want to override the active SDK. This release was tested with SDK 9.3.1.

- Run `sh script/build.sh fr955` to create `bin/fr955/DBScript.prg`. Replace `fr955` with a [profile ID](COMPATIBILITY.md). The default is `fr945lte`.
- With the simulator open, run `sh script/test-devices.sh` for all profiles or `sh script/test-devices.sh fr255 fenix7x` for a subset.
- Run `sh script/build.sh store` with all listed profiles installed to export `bin/QuillQuartz.iq`.
