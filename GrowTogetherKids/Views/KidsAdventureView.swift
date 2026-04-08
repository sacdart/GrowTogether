import SwiftUI

struct KidsAdventureView: View {
    @Environment(KidsAppStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(store.adventures) { adventure in
                        KidsPanel(
                            title: adventure.title,
                            subtitle: adventure.goal
                        ) {
                            VStack(alignment: .leading, spacing: 14) {
                                HStack(alignment: .top, spacing: 14) {
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .fill(adventure.theme.softFill)
                                        .frame(width: 70, height: 70)
                                        .overlay(
                                            Image(systemName: adventure.systemImage)
                                                .font(.system(size: 28, weight: .bold))
                                                .foregroundStyle(adventure.theme.tint)
                                        )

                                    VStack(alignment: .leading, spacing: 8) {
                                        Text(adventure.summary)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)

                                        Text("\(adventure.durationMinutes) minutes • +\(adventure.starReward) stars")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(adventure.theme.tint)
                                    }
                                }

                                Button {
                                    store.launchAdventure(adventure)
                                } label: {
                                    Text("Play \(adventure.title)")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(adventure.theme.tint)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Color.kidsPaper.ignoresSafeArea())
            .navigationTitle("Play")
        }
    }
}
