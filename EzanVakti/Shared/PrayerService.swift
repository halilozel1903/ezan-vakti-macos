import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking // Linux, where CI runs the tests
#endif

enum PrayerServiceError: LocalizedError {
    case invalidResponse, unknownPlace, outsideTurkiye

    var errorDescription: String? {
        switch self {
        case .invalidResponse: localized("Vakit bilgileri alınamadı. İnternet bağlantınızı kontrol edin.")
        case .unknownPlace: localized("Bu yer haritada bulunamadı. Başka bir yer seçin.")
        case .outsideTurkiye: localized("Konumunuz Türkiye dışında görünüyor. Lütfen bir il veya ilçe seçin.")
        }
    }
}

struct PrayerService: Sendable {
    var session: URLSession = .shared

    private struct APIResponse: Decodable {
        let code: Int
        let data: [APIDay]
    }
    private struct APIDay: Decodable {
        let timings: [String: String]
        let date: APIDate
    }
    private struct APIDate: Decodable {
        let gregorian: GregorianDate
    }
    private struct GregorianDate: Decodable {
        let date: String
    }

    func fetch(district: String, latitude: Double, longitude: Double, now: Date = Date()) async throws -> PrayerSnapshot {
        let current = IstanbulClock.calendar.dateComponents([.year, .month], from: now)
        let nextMonth = IstanbulClock.calendar.date(byAdding: .month, value: 1, to: now)!
        let upcoming = IstanbulClock.calendar.dateComponents([.year, .month], from: nextMonth)
        var days = try await month(year: current.year!, month: current.month!, latitude: latitude, longitude: longitude)
        days += try await month(year: upcoming.year!, month: upcoming.month!, latitude: latitude, longitude: longitude)
        return PrayerSnapshot(district: district, latitude: latitude, longitude: longitude, days: days, fetchedAt: now)
    }

    private func month(year: Int, month: Int, latitude: Double, longitude: Double) async throws -> [PrayerDay] {
        var url = URLComponents(string: "https://api.aladhan.com/v1/calendar/\(year)/\(month)")!
        url.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "method", value: "13"), // Diyanet İşleri Başkanlığı
            URLQueryItem(name: "timezonestring", value: IstanbulClock.zone.identifier),
        ]
        var request = URLRequest(url: url.url!)
        request.timeoutInterval = 20
        let (data, response) = try await session.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw PrayerServiceError.invalidResponse }
        return try Self.days(from: data)
    }

    static func days(from data: Data) throws -> [PrayerDay] {
        guard let decoded = try? JSONDecoder().decode(APIResponse.self, from: data), decoded.code == 200 else {
            throw PrayerServiceError.invalidResponse
        }
        return decoded.data.compactMap { item in
            let dateParts = item.date.gregorian.date.split(separator: "-")
            guard dateParts.count == 3 else { return nil }
            let key = "\(dateParts[2])-\(dateParts[1])-\(dateParts[0])"
            var times: [Prayer: String] = [:]
            for prayer in Prayer.allCases {
                guard let raw = item.timings[prayer.apiKey] else { return nil }
                let time = String(raw.prefix(5))
                guard IstanbulClock.date(from: key, time: time) != nil else { return nil }
                times[prayer] = time
            }
            return PrayerDay(date: key, times: times)
        }
    }
}
