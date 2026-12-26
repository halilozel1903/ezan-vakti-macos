import SwiftUI

@main struct EzanVaktiApp: App {
    @NSApplicationDelegateAdaptor(EzanVaktiDelegate.self) private var appDelegate
    @StateObject private var store = PrayerStore.shared

    var body: some Scene {
        MenuBarExtra {
            PrayerPanel(store: store)
        } label: {
            TimelineView(.periodic(from: .now, by: 30)) { timeline in
                if let next = store.snapshot?.next(after: timeline.date) {
                    Label {
                        Text(verbatim: "\(next.prayer.title) \(remainingText(from: timeline.date, to: next.date))")
                    } icon: {
                        Image(systemName: "moon.stars.fill")
                    }
                    .labelStyle(.titleAndIcon)
                } else {
                    Label("Ezan Vakti", systemImage: "moon.stars.fill")
                }
            }
        }
        .menuBarExtraStyle(.window)
    }
}
