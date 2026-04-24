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
            .background(KidsPlayroomBackground())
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
                    let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

                    VStack(alignment: .leading, spacing: 12) {
                        Image(systemName: badge.systemImage)
                            .font(.title)
                            .foregroundStyle(unlocked ? Color.kidsSun : Color.secondary)
                            .frame(width: 50, height: 50)
                            .background(Color.kidsCloud.opacity(0.9))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.kidsOutline, lineWidth: 2))

                        Text(badge.title)
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundStyle(Color.kidsInk)

                        Text(badge.summary)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.kidsInk.opacity(0.70))

                        Text(unlocked ? "Open" : "\(badge.starsRequired) stars")
                            .font(.system(size: 13, weight: .black, design: .rounded))
                            .foregroundStyle(unlocked ? Color.kidsCoral : Color.secondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
                    .padding(16)
                    .background {
                        ZStack {
                            shape
                                .fill((unlocked ? Color.kidsSun : Color.kidsOcean).opacity(0.22))
                                .offset(y: 6)

                            shape
                                .fill(unlocked ? Color.kidsSun.opacity(0.18) : Color.kidsShell)
                        }
                    }
                    .overlay {
                        shape
                            .stroke(Color.kidsOutline, lineWidth: 3)
                    }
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
                .buttonStyle(KidsOutlineButtonStyle(tint: .kidsCoral))
            }
        }
    }
}
