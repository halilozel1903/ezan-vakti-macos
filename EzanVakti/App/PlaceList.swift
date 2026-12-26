import SwiftUI

/// The search field and the list of places, for the panel and for the window of the first launch.
struct PlaceList: View {
    @ObservedObject var store: PrayerStore
    var onSelected: () -> Void = {}
    @State private var search = ""

    var body: some View {
        VStack(spacing: 10) {
            TextField("İl veya ilçe ara", text: $search)
                .textFieldStyle(.roundedBorder)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 2) {
                    section("İstanbul ilçeleri", names: Places.matching(search, in: Places.districts))
                    section("Diğer iller", names: Places.matching(search, in: Places.provinces))
                }
            }
        }
    }

    @ViewBuilder
    private func section(_ title: LocalizedStringKey, names: [String]) -> some View {
        if !names.isEmpty {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 10).padding(.top, 8)
            ForEach(names, id: \.self, content: row)
        }
    }

    private func row(_ name: String) -> some View {
        Button {
            Task {
                if await store.select(name) { onSelected() }
            }
        } label: {
            HStack {
                Text(verbatim: name)
                Spacer()
                if name == store.snapshot?.district {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.orange)
                }
            }
            .font(.system(size: 13))
            .padding(.horizontal, 10).frame(height: 31)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(name == store.snapshot?.district ? .isSelected : [])
    }
}
