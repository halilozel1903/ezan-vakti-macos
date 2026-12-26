import Foundation
import Testing
@testable import PrayerSchedule

private func day(_ date: String) -> PrayerDay {
    PrayerDay(date: date, times: [
        .imsak: "05:20", .gunes: "06:45", .ogle: "13:00", .ikindi: "16:20", .aksam: "19:00", .yatsi: "20:20",
    ])
}

private func snapshot(_ days: [String], fetchedAt: Date = .now) -> PrayerSnapshot {
    PrayerSnapshot(district: "Fatih", latitude: 41, longitude: 29, days: days.map(day), fetchedAt: fetchedAt)
}

private func instant(_ day: String, _ time: String) throws -> Date {
    try #require(IstanbulClock.date(from: day, time: time))
}

@Suite("Schedule")
struct ScheduleTests {
    @Test func theNightEndsWithTheImsakOfTomorrow() throws {
        let schedule = snapshot(["2026-09-26", "2026-09-27"])
        let now = try instant("2026-09-26", "23:58")
        let next = try #require(schedule.next(after: now))
        #expect(schedule.current(at: now)?.prayer == .yatsi)
        #expect(next.prayer == .imsak)
        #expect(next.isTomorrow)
        #expect(remainingMinutes(from: now, to: next.date) == 322)
    }

    @Test func afterMidnightItIsStillTheNightOfYesterday() throws {
        let schedule = snapshot(["2026-09-26", "2026-09-27"])
        let now = try instant("2026-09-27", "01:00")
        #expect(schedule.current(at: now)?.prayer == .yatsi)
        #expect(schedule.next(after: now)?.isTomorrow == false)
    }

    @Test func aPrayerStartsOnItsMinute() throws {
        let schedule = snapshot(["2026-09-26"])
        #expect(schedule.next(after: try instant("2026-09-26", "12:59"))?.prayer == .ogle)
        let noon = try instant("2026-09-26", "13:00")
        #expect(schedule.current(at: noon)?.prayer == .ogle)
        #expect(schedule.next(after: noon)?.prayer == .ikindi)
    }

    @Test func aScheduleNeedsTheDayAfterAndANewCopyTwiceADay() throws {
        let now = try instant("2026-09-26", "13:00")
        #expect(snapshot(["2026-09-26", "2026-09-27"], fetchedAt: now).isCurrent(at: now))
        #expect(!snapshot(["2026-09-26"], fetchedAt: now).isCurrent(at: now), "tomorrow is missing")
        #expect(!snapshot(["2026-09-26", "2026-09-27"], fetchedAt: now.addingTimeInterval(-13 * 3600)).isCurrent(at: now))
    }

    @Test func aStartedMinuteCounts() {
        let now = Date(timeIntervalSince1970: 0)
        #expect(remainingMinutes(from: now, to: now.addingTimeInterval(61)) == 2)
        #expect(remainingMinutes(from: now, to: now.addingTimeInterval(-60)) == 0)
        #expect(remainingText(from: now, to: now.addingTimeInterval(134 * 60)) == "2 sa 14 dk")
        #expect(remainingText(from: now, to: now.addingTimeInterval(59 * 60)) == "59 dk")
    }

    @Test func capitalsAreTurkish() {
        #expect(Prayer.allCases.map { $0.capitals(in: Locale(identifier: "tr_TR")) } == ["İMSAK", "GÜNEŞ", "ÖĞLE", "İKİNDİ", "AKŞAM", "YATSI"])
    }
}

@Suite("Answer of AlAdhan")
struct ServiceTests {
    @Test func readsTheTimes() throws {
        let json = """
        {"code": 200, "status": "OK", "data": [{
          "timings": {"Fajr": "06:48 (+03)", "Sunrise": "08:19 (+03)", "Dhuhr": "13:14 (+03)", "Asr": "15:34 (+03)",
                      "Maghrib": "17:59 (+03)", "Isha": "19:25 (+03)", "Midnight": "00:24 (+03)"},
          "date": {"readable": "26 Dec 2026", "gregorian": {"date": "26-12-2026", "format": "DD-MM-YYYY"}}}]}
        """
        let days = try PrayerService.days(from: Data(json.utf8))
        #expect(days.map(\.date) == ["2026-12-26"])
        #expect(days.first?.time(for: .imsak) == "06:48")
        #expect(days.first?.time(for: .yatsi) == "19:25")
    }

    @Test(arguments: [#"{"code": 400, "data": "Please specify a valid date"}"#, "<html>", ""])
    func anotherAnswerIsAnError(text: String) {
        #expect(throws: PrayerServiceError.self) { try PrayerService.days(from: Data(text.utf8)) }
    }
}

@Suite("Places")
struct PlaceTests {
    @Test func everyProvinceIsInTheLists() {
        #expect(Places.districts.count == 39)
        #expect(Places.provinces.count == 80, "Istanbul is there with its districts")
        #expect(Set(Places.districts + Places.provinces).count == 119)
    }

    @Test(arguments: [("isparta", "Isparta"), ("ISPARTA", "Isparta"), ("izmir", "İzmir"), ("sanli", "Şanlıurfa"), ("Çank", "Çankırı"), (" mus", "Muş")])
    func findsAProvinceOnAnyKeyboard(text: String, name: String) {
        #expect(Places.matching(text, in: Places.provinces).contains(name))
    }

    @Test func anEmptySearchShowsAll() {
        #expect(Places.matching(" ", in: Places.districts) == Places.districts)
    }

    @Test func addressesNameTheCity() {
        #expect(Places.address(of: "Kadıköy") == "Kadıköy, İstanbul, Türkiye")
        #expect(Places.address(of: "Ankara") == "Ankara, Türkiye")
    }
}
