import AppKit
@preconcurrency import CoreLocation
import SwiftUI
import WidgetKit

@MainActor final class PrayerStore: ObservableObject {
    static let shared = PrayerStore()
    @Published private(set) var snapshot: PrayerSnapshot?
    @Published private(set) var loading = false
    /// The time of the menu bar. It moves on at every full minute.
    @Published private(set) var now = Date.now
    @Published var errorMessage: String?
    @Published var showingPlaces = false

    let location = LocationProvider()
    private let service = PrayerService()
    private let resolver = PlaceResolver()
    private var refreshTimer: Timer?
    private var minuteTimer: Timer?

    init() {
        snapshot = SharedSnapshot.load()
        location.onLocation = { [weak self] place in
            Task { await self?.useCurrentLocation(place) }
        }
        location.onError = { [weak self] message in
            Task { await self?.locationFailed(message) }
        }
        WidgetCenter.shared.reloadAllTimelines()
        Task { await refreshIfNeeded() }
        // The app stays open for weeks, so it looks for new days on its own and when the Mac wakes up.
        refreshTimer = .scheduledTimer(withTimeInterval: 30 * 60, repeats: true) { [weak self] _ in
            Task { @MainActor in await self?.refreshIfNeeded() }
        }
        let nextMinute = Calendar.current.nextDate(after: .now, matching: DateComponents(second: 0), matchingPolicy: .nextTime)
        let minuteTimer = Timer(fire: nextMinute ?? .now, interval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.now = .now }
        }
        // Also while a menu is open.
        RunLoop.main.add(minuteTimer, forMode: .common)
        self.minuteTimer = minuteTimer
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.now = .now
                await self?.refreshIfNeeded()
            }
        }
    }

    var needsLocationChoice: Bool { !SharedSnapshot.defaults.bool(forKey: SharedSnapshot.selectedKey) }

    func refreshIfNeeded() async {
        guard !loading, snapshot?.isCurrent(at: .now) != true else { return }
        await reload()
        // Without a connection, the stored times of today are still right.
        if snapshot?.day(for: .now) != nil { errorMessage = nil }
    }

    func reload() async {
        await load(
            snapshot?.district ?? DefaultLocation.district,
            latitude: snapshot?.latitude ?? DefaultLocation.latitude,
            longitude: snapshot?.longitude ?? DefaultLocation.longitude)
    }

    /// Returns whether the times of the place are on the screen.
    @discardableResult
    func select(_ place: String) async -> Bool {
        loading = true
        errorMessage = nil
        do {
            var latitude = DefaultLocation.latitude
            var longitude = DefaultLocation.longitude
            if place != DefaultLocation.district {
                let point = try await resolver.coordinate(of: place)
                (latitude, longitude) = (point.latitude, point.longitude)
            }
            return await load(place, latitude: latitude, longitude: longitude, isChoice: true)
        } catch {
            errorMessage = (error as? PrayerServiceError ?? .unknownPlace).localizedDescription
            loading = false
            return false
        }
    }

    func useCurrentLocation(_ location: CLLocation) async {
        loading = true
        errorMessage = nil
        do {
            let place = try await resolver.name(of: location)
            await load(
                place, latitude: location.coordinate.latitude, longitude: location.coordinate.longitude, isChoice: true)
        } catch {
            await locationFailed((error as? PrayerServiceError ?? .unknownPlace).localizedDescription)
        }
    }

    /// Keeps the place that is shown.
    private func locationFailed(_ message: String) async {
        loading = false
        if snapshot == nil { await reload() }
        errorMessage = message
    }

    @discardableResult
    private func load(_ place: String, latitude: Double, longitude: Double, isChoice: Bool = false) async -> Bool {
        loading = true
        errorMessage = nil
        defer { loading = false }
        do {
            let fresh = try await service.fetch(district: place, latitude: latitude, longitude: longitude)
            snapshot = fresh
            if isChoice {
                SharedSnapshot.defaults.set(true, forKey: SharedSnapshot.selectedKey)
                showingPlaces = false
            }
            SharedSnapshot.save(fresh)
            WidgetCenter.shared.reloadAllTimelines()
            return true
        } catch {
            errorMessage = PrayerServiceError.invalidResponse.localizedDescription
            return false
        }
    }
}

@MainActor final class LocationProvider: NSObject, CLLocationManagerDelegate {
    var onLocation: ((CLLocation) -> Void)?
    var onError: ((String) -> Void)?
    private let manager = CLLocationManager()
    private var requestPending = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func request() {
        requestPending = true
        switch manager.authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorized, .authorizedAlways: manager.requestLocation()
        default:
            requestPending = false
            onError?(localized("Konum izni kapalı. Sistem Ayarları’ndan izin verin veya listeden seçin."))
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            let status = self.manager.authorizationStatus
            if requestPending && (status == .authorized || status == .authorizedAlways) {
                self.manager.requestLocation()
            } else if requestPending && status == .denied {
                requestPending = false
                onError?(localized("Konum izni kapalı. Sistem Ayarları’ndan izin verin veya listeden seçin."))
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in
            requestPending = false
            onLocation?(location)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        let message = localized("Konum alınamadı. Yeniden deneyin veya listeden seçin.")
        Task { @MainActor in
            requestPending = false
            onError?(message)
        }
    }
}
