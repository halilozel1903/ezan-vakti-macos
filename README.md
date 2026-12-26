# Ezan Vakti for macOS

[![CI](https://github.com/halilozel1903/ezan-vakti-macos/actions/workflows/ci.yml/badge.svg)](https://github.com/halilozel1903/ezan-vakti-macos/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/halilozel1903/ezan-vakti-macos)](https://github.com/halilozel1903/ezan-vakti-macos/releases/latest)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-0A84FF)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

Prayer times for Türkiye in the menu bar of your Mac, with desktop widgets. In Turkish and English.

| The times in English | The times in Turkish | Choose a place |
| :---: | :---: | :---: |
| <img src="docs/screenshots/panel-en.png" width="220" alt="The times in English"> | <img src="docs/screenshots/panel-tr.png" width="220" alt="The times in Turkish"> | <img src="docs/screenshots/place.png" width="220" alt="Choose a place"> |

## Features

- The next prayer and the time that is left are always in the menu bar.
- A click shows the six times of the day, with a countdown and the progress since the last prayer.
- All 81 provinces, and the 39 districts of Istanbul. Search without Turkish letters, or use your location.
- Small, medium and large widgets for the desktop and Notification Center.
- The times of this month and the next one are stored, so the app also works offline. It looks for new times twice a day.
- No account, no ads and no analytics.

## Install

Download the zip from the [latest release](https://github.com/halilozel1903/ezan-vakti-macos/releases/latest), unzip it and move `EzanVakti.app` to your Applications folder. The app is not notarized: the first time, macOS blocks it, and you allow it in **System Settings → Privacy & Security → Open Anyway**.

To add a widget, open the app once. Then choose **Edit Widgets** in the menu of the desktop and search for **Ezan Vakti**. If a widget still looks old after an update, remove it and add it again.

## Build from source

You need Xcode 16 or later. Open `EzanVakti.xcodeproj` and choose your development team for the targets **EzanVakti** and **EzanWidget**. The app shares the times with the widget through an app group. If the group is not available for your team, change `group.com.halilozel.EzanVakti` in both entitlement files and in [`PrayerModels.swift`](EzanVakti/Shared/PrayerModels.swift).

The project file comes from [`project.yml`](project.yml). After a change there, run `xcodegen generate` ([XcodeGen](https://github.com/yonaskolb/XcodeGen)).

## How it is built

| Part | What is in it |
|---|---|
| [`EzanVakti/App`](EzanVakti/App) | The menu bar app, the panel, the list of places and the location |
| [`EzanVakti/Widget`](EzanVakti/Widget) | The WidgetKit extension |
| [`EzanVakti/Shared`](EzanVakti/Shared) | The schedule, the places, the AlAdhan client and the texts in both languages |
| [`Tests`](Tests) | Tests of the schedule, the places and the client |
| [`UITests`](UITests) | A test that chooses a place and reads the live times |

The shared code doesn't import SwiftUI, so its tests also run on Linux:

```bash
swift test
```

## Where the times come from

The times come from the [AlAdhan API](https://aladhan.com/prayer-times-api) with method 13, which AlAdhan calls "Diyanet İşleri Başkanlığı, Turkey (experimental)". They are calculated and can differ from the official timetable of the [Diyanet](https://namazvakitleri.diyanet.gov.tr/) by some minutes.

The app sends the coordinates of your place to AlAdhan, and the name of the place to Apple to find the coordinates. It uses your location only after you allow it.

## Contributing

Issues and pull requests are welcome.

If this project helps you, you can [buy me a coffee](https://www.buymeacoffee.com/halilozel1903).

## License

The code is available under the [MIT License](LICENSE).
