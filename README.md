# Quill & Quartz

[![Buy me a coffee](https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?style=for-the-badge&logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/clmaddox)

Quill & Quartz brings the charm of a handwritten journal to your wrist, with flowing cursive and a subtle graph-paper backdrop.

Designed for the **Garmin Forerunner 945 LTE**, Quill & Quartz shows the next sunrise or sunset, date, weather, time, step progress, two activity readings, Bluetooth, notifications, and battery level.

| Day mode | Night mode |
| :---: | :---: |
| <img src="screenshots/day.png" alt="Quill & Quartz with blue cursive time on light graph paper" width="240"> | <img src="screenshots/night.png" alt="Quill & Quartz with white cursive time on dark graph paper" width="240"> |

*Watch face previews with sample readings.*

## Install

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

The 945 LTE displays 64 colors. Quill & Quartz uses the closest available shade for custom colors. If you use Automatic, pick a shade that works on both backgrounds.

## Build from source

The Connect IQ project is in [script/](script/). On macOS, install the Garmin Connect IQ SDK, the Forerunner 945 LTE device profile, and Node.js. Place your own developer key at `local.der` in the repository root, then run `sh script/build.sh`. The checks run before compilation and the build goes to `bin/DBScript.prg`.
