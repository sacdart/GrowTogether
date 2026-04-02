import SwiftUI

struct LibraryView: View {
    @Environment(AppStore.self) private var store
    @State private var selectedMode: ParentSupportMode = .guidedIndependent

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    summaryCard
                    areaFilters

                    if store.libraryCards.isEmpty {
                        Text("No videos match the current filters yet.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
                    } else {
                        ForEach(store.libraryCards) { card in
                            RecommendationTile(
                                card: card,
                                actionTitle: "Use this in session",
                                action: {
                                    store.startSession(mode: selectedMode, recommendation: card)
                                }
                            )
                        }
                    }
                }
                .padding(20)
            }
            .background(Color.growPaper.ignoresSafeArea())
            .navigationTitle("Library")
            .refreshable {
                await store.refreshRecommendations()
            }
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Blueprint-aligned browsing")
                .font(.title3.bold())

            Text("This library keeps recommendations age-matched, removes endless scrolling, and lets you launch any session with a chosen parent support level.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Session mode")
                .font(.headline)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(ParentSupportMode.allCases) { mode in
                        ChoicePill(
                            title: mode.title,
                            systemImage: mode.systemImage,
                            isSelected: selectedMode == mode,
                            tint: mode.tint
                        ) {
                            selectedMode = mode
                        }
                        .frame(width: 200)
                    }
                }
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var areaFilters: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Developmental area")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
                ChoicePill(title: "All", isSelected: store.selectedAreaFilter == nil) {
                    store.selectAreaFilter(nil)
                }

                ForEach(DevelopmentalArea.allCases) { area in
                    ChoicePill(
                        title: area.title,
                        isSelected: store.selectedAreaFilter == area,
                        tint: area.tint
                    ) {
                        store.selectAreaFilter(area == store.selectedAreaFilter ? nil : area)
                    }
                }
            }
        }
        .padding(18)
        .background(Color.growCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
