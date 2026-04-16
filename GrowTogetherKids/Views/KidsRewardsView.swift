import SwiftUI

struct KidsRewardsView: View {
    @Environment(KidsAppStore.self) private var store

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    progressCard
                    badgesCard
                    grownUpCorner
                }
                .padding(20)
            }
            .background(Color.kidsPaper.ignoresSafeArea())
            .navigationTitle("My Stars")
        }
    }

    private var progressCard: some View {
        KidsPanel(
            title: "You are growing",
            subtitle: store.nextBadge == nil ? "Every badge is open." : "Your next badge is getting closer."
        ) {
            VStack(alignment: .leading, spacing: 14) {
                Text("\(store.earnedStars) stars")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.kidsInk)

                KidsProgressStrip(progress: store.progressToNextBadge, tint: .kidsCoral)

                if let nextBadge = store.nextBadge {
                    Text("Next badge: \(nextBadge.title)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.kidsInk)
                } else {
                    Text("You opened every badge in this demo.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var badgesCard: some View {
        KidsPanel(
            title: "Badge shelf",
            subtitle: "Each badge shows one clear win."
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

                        Text(unlocked ? "Open" : "\(badge.starsRequired) stars")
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

    private var grownUpCorner: some View {
        KidsPanel(
            title: "Grown-up corner",
            subtitle: "Small tools for the adult helping with setup."
        ) {
            VStack(alignment: .leading, spacing: 12) {
                if let profile = store.profile {
                    HStack {
                        Text("Pair code")
                            .font(.headline)

                        Spacer()

                        Text(profile.demoPairCode)
                            .font(.title3.monospaced().weight(.bold))
                            .foregroundStyle(Color.kidsCoral)
                    }
                }

                Text("A grown-up can use this code later. The child side keeps working on its own today.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Button(role: .destructive) {
                    store.resetDemo()
                } label: {
                    Text("Reset child app")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
    }
}
