import SwiftUI

@main struct EzanVaktiApp: App {
    @NSApplicationDelegateAdaptor(EzanVaktiDelegate.self) private var appDelegate
    @StateObject private var store = PrayerStore.shared

    var body: some Scene {
        MenuBarExtra {
            PrayerPanel(store: store)
        } label: {
            // No TimelineView here: on macOS 27 it draws the label of a MenuBarExtra again without an end.
            if let next = store.snapshot?.next(after: store.now) {
                Label {
                    Text(verbatim: "\(next.prayer.title) \(remainingText(from: store.now, to: next.date))")
                } icon: {
                    Image(systemName: "moon.stars.fill")
                }
                .labelStyle(.titleAndIcon)
            } else {
                Label("Ezan Vakti", systemImage: "moon.stars.fill")
            }
        }
        .menuBarExtraStyle(.window)
    }
}
