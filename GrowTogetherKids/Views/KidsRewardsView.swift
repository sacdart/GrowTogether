import SwiftUI

struct KidsRewardsView: View {
    @Environment(KidsAppStore.self) private var store

    private let columns = [GridItem(.adaptive(minimum: 160), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    progressCard

                    KidsPanel(
                        title: "Badges",
                        subtitle: "Keep going to unlock every celebration card."
                    ) {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(store.badges) { badge in
                                let unlocked = store.isUnlocked(badge)

                                VStack(alignment: .leading, spacing: 12) {
                                    Image(systemName: badge.systemImage)
                                        .font(.title)
                                        .foregroundStyle(unlocked ? Color.kidsSun : Color.secondary)

                                    Text(badge.title)
                                        .font(.headline)
                                        .foregroundStyle(Color.kidsInk)

                                    Text(badge.summary)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)

                                    Text(unlocked ? "Unlocked" : "\(badge.starsRequired) stars needed")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(unlocked ? Color.kidsCoral : Color.secondary)
                                }
                                .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
                                .padding(16)
                                .background(unlocked ? Color.kidsSun.opacity(0.18) : Color.kidsShell)
                                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                                        .stroke(unlocked ? Color.kidsSun.opacity(0.5) : Color.secondary.opacity(0.12), lineWidth: 1)
                                )
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Color.kidsPaper.ignoresSafeArea())
            .navigationTitle("Rewards")
        }
    }

    private var progressCard: some View {
        KidsPanel(
            title: "Star progress",
            subtitle: store.nextBadge == nil ? "Every badge is unlocked." : "Your next badge is almost here."
        ) {
            VStack(alignment: .leading, spacing: 14) {
                Text("\(store.earnedStars) total stars")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.kidsInk)

                KidsProgressStrip(progress: store.progressToNextBadge, tint: .kidsCoral)

                if let nextBadge = store.nextBadge {
                    Text("Next up: \(nextBadge.title) at \(nextBadge.starsRequired) stars.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("You already unlocked every badge in the demo.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
