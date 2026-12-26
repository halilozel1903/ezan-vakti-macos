// swift-tools-version: 6.0
// The app is built by EzanVakti.xcodeproj. This package runs the tests of the schedule on any machine: swift test
import PackageDescription

let package = Package(
    name: "PrayerSchedule",
    defaultLocalization: "tr",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "PrayerSchedule", path: "EzanVakti/Shared", exclude: ["Localizable.xcstrings"]),
        .testTarget(name: "PrayerScheduleTests", dependencies: ["PrayerSchedule"], path: "Tests"),
    ]
)
