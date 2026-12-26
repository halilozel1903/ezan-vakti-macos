import AppKit
import SwiftUI

@MainActor final class EzanVaktiDelegate: NSObject, NSApplicationDelegate {
    /// The UI tests start the app with `-ShowInDock YES`, because they can't activate an app without a Dock icon.
    func applicationWillFinishLaunching(_ notification: Notification) {
        if UserDefaults.standard.bool(forKey: "ShowInDock") { NSApp.setActivationPolicy(.regular) }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        if PrayerStore.shared.needsLocationChoice {
            LocationChoiceWindow.shared.show()
        }
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        if urls.contains(where: { $0.scheme == "ezanvakti" }) {
            LocationChoiceWindow.shared.show()
        }
    }
}

@MainActor final class LocationChoiceWindow {
    static let shared = LocationChoiceWindow()
    private var window: NSWindow?

    func show() {
        if window == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 410, height: 530),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            window.title = localized("Konum seçimi")
            window.contentView = NSHostingView(rootView: LocationChoiceView())
            window.isReleasedWhenClosed = false
            window.center()
            self.window = window
        }
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func close() { window?.close() }
}

struct LocationChoiceView: View {
    @ObservedObject private var store = PrayerStore.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(spacing: 10) {
                Image(systemName: "moon.stars.fill").foregroundStyle(.orange)
                Text("Ezan Vakti").font(.system(size: 22, weight: .bold, design: .rounded))
            }
            Text("Vakitler nerede gösterilsin?")
                .font(.system(size: 18, weight: .semibold))
            Text("Konumunuza izin verin ya da bir il veya İstanbul ilçesi seçin.")
                .font(.system(size: 12)).foregroundStyle(.secondary)

            Button {
                store.location.request()
            } label: {
                Label("Konumumu kullan", systemImage: "location.fill")
                    .frame(maxWidth: .infinity).padding(10)
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)

            PlaceList(store: store) { LocationChoiceWindow.shared.close() }

            if store.loading { ProgressView("Vakitler alınıyor…").controlSize(.small) }
            if let error = store.errorMessage {
                Text(verbatim: error).font(.system(size: 11)).foregroundStyle(.orange)
            }
            Text("Koordinatlar yalnızca vakitleri almak için AlAdhan’a gönderilir.")
                .font(.system(size: 10)).foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(width: 410, height: 530)
        .background(Color(red: 0.10, green: 0.13, blue: 0.18))
        .environment(\.colorScheme, .dark)
        .onChange(of: store.snapshot?.district) { _, _ in
            // The current location answers later than the button.
            if !store.needsLocationChoice { LocationChoiceWindow.shared.close() }
        }
    }
}
