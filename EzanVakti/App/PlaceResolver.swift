@preconcurrency import CoreLocation

/// Finds the coordinates of a name and the name of coordinates with Apple's geocoder.
@MainActor
final class PlaceResolver {
    private let geocoder = CLGeocoder()

    func coordinate(of place: String) async throws -> CLLocationCoordinate2D {
        let marks = try await geocoder.geocodeAddressString(
            Places.address(of: place), in: nil, preferredLocale: Locale(identifier: "tr_TR"))
        guard let point = marks.first?.location?.coordinate else { throw PrayerServiceError.unknownPlace }
        return point
    }

    func name(of location: CLLocation) async throws -> String {
        let marks = try await geocoder.reverseGeocodeLocation(location, preferredLocale: Locale(identifier: "tr_TR"))
        guard let mark = marks.first, mark.isoCountryCode == "TR" else { throw PrayerServiceError.outsideTurkiye }
        let province = mark.administrativeArea ?? ""
        if province.localizedStandardContains("İstanbul") {
            let district = mark.subAdministrativeArea ?? mark.locality ?? province
            return Places.known(district, in: Places.districts) ?? district
        }
        return Places.known(province, in: Places.provinces) ?? mark.locality ?? province
    }
}
