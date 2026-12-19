# Quill & Quartz compatibility

The table lists the 25 profiles tested in Garmin’s Connect IQ simulator for version 1.1.0. Several models share a profile. The store package includes 53 hardware part numbers.

The design keeps its original 240-pixel artwork centered on round 240, 260, and 280 pixel displays. On larger displays, the graph paper extends to the rim. The 945 LTE and standard 945 use different profiles. Only the LTE version is supported.

Each profile passed three automated simulator tests covering the watch face update path, data fields, preset colors, and custom hex settings. The update test uses a narrow drawing buffer at device width to fit the watch memory limit. Separate layout checks verify bitmap and clipping coordinates. These checks do not measure real sensor accuracy, battery life, or the appearance of each physical display.

| Models in the SDK | Diameter (px) | Profile ID |
| --- | ---: | --- |
| fēnix® 6 / 6 Solar / 6 Dual Power | 260 | `fenix6` |
| fēnix® 6 Pro / 6 Sapphire / 6 Pro Solar / 6 Pro Dual Power / quatix® 6 | 260 | `fenix6pro` |
| fēnix® 6S / 6S Solar / 6S Dual Power | 240 | `fenix6s` |
| fēnix® 6S Pro / 6S Sapphire / 6S Pro Solar / 6S Pro Dual Power | 240 | `fenix6spro` |
| fēnix® 6X Pro / 6X Sapphire / 6X Pro Solar / tactix® Delta Sapphire / Delta Solar / Delta Solar - Ballistics Edition / quatix® 6X / 6X Solar / 6X Dual Power | 280 | `fenix6xpro` |
| fēnix® 7 / quatix® 7 | 260 | `fenix7` |
| fēnix® 7 Pro | 260 | `fenix7pro` |
| fēnix® 7 Pro - Solar Edition (no Wi-Fi) | 260 | `fenix7pronowifi` |
| fēnix® 7S | 240 | `fenix7s` |
| fēnix® 7S Pro | 240 | `fenix7spro` |
| fēnix® 7X / tactix® 7 / quatix® 7X Solar / Enduro™ 2 | 280 | `fenix7x` |
| fēnix® 7X Pro | 280 | `fenix7xpro` |
| fēnix® 7X Pro - Solar Edition (no Wi-Fi) | 280 | `fenix7xpronowifi` |
| Forerunner® 255 | 260 | `fr255` |
| Forerunner® 255 Music | 260 | `fr255m` |
| Forerunner® 945 LTE | 240 | `fr945lte` |
| Forerunner® 955 / Solar | 260 | `fr955` |
| MARQ® Adventurer | 240 | `marqadventurer` |
| MARQ® Athlete | 240 | `marqathlete` |
| MARQ® Aviator | 240 | `marqaviator` |
| MARQ® Captain / MARQ® Captain: American Magic Edition | 240 | `marqcaptain` |
| MARQ® Commander | 240 | `marqcommander` |
| MARQ® Driver | 240 | `marqdriver` |
| MARQ® Expedition | 240 | `marqexpedition` |
| MARQ® Golfer | 240 | `marqgolfer` |
