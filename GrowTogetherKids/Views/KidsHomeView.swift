import SwiftUI

struct KidsHomeView: View {
    @Environment(KidsAppStore.self) private var store

    private let columns = [GridItem(.adaptive(minimum: 140), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    heroCard

                    HStack(spacing: 12) {
                        KidsMetricBubble(
                            value: "\(store.earnedStars)",
                            title: "Stars",
                            systemImage: "star.fill",
                            tint: .kidsSun
                        )

                        KidsMetricBubble(
                            value: "\(store.streakDays)",
                            title: "Day streak",
                            systemImage: "flame.fill",
                            tint: .kidsCoral
                        )

                        KidsMetricBubble(
                            value: "\(store.completedRoutineCount)/\(store.routines.count)",
                            title: "Routines",
                            systemImage: "checkmark.circle.fill",
                            tint: .kidsMint
                        )
                    }

                    moodSection
                    adventureSection
                    parentLinkSection
                }
                .padding(20)
            }
            .background(Color.kidsPaper.ignoresSafeArea())
            .navigationTitle("Home")
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(greeting)
                .font(.headline)
                .foregroundStyle(.white.opacity(0.9))

            Text(store.sparkleMessage)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            if let profile = store.profile {
                Text("\(profile.name) • Age \(profile.age) • \(profile.avatar.title) buddy")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.92))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(LinearGradient.kidsHero)
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
    }

    private var moodSection: some View {
        KidsPanel(
            title: "How do you feel?",
            subtitle: "Pick a mood and we will spotlight a matching activity."
        ) {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(KidMood.allCases) { mood in
                    KidsSelectableCard(
                        title: mood.title,
                        systemImage: mood.systemImage,
                        tint: mood.tint,
                        isSelected: store.selectedMood == mood
                    ) {
                        store.selectMood(mood)
                    }
                }
            }
        }
    }

    private var adventureSection: some View {
        let adventure = store.featuredAdventure

        return KidsPanel(
            title: "Featured adventure",
            subtitle: adventure.goal
        ) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 14) {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(adventure.theme.softFill)
                        .frame(width: 72, height: 72)
                        .overlay(
                            Image(systemName: adventure.systemImage)
                                .font(.system(size: 30, weight: .bold))
                                .foregroundStyle(adventure.theme.tint)
                        )

                    VStack(alignment: .leading, spacing: 6) {
                        Text(adventure.title)
                            .font(.headline)
                            .foregroundStyle(Color.kidsInk)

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
                    store.activeTab = .play
                } label: {
                    Text("Open this adventure")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(adventure.theme.tint)
            }
        }
    }

    private var parentLinkSection: some View {
        KidsPanel(
            title: "Parent link",
            subtitle: "This is demo-ready, not fully connected yet."
        ) {
            VStack(alignment: .leading, spacing: 12) {
                if let profile = store.profile {
                    HStack {
                        Label(profile.linkState.title, systemImage: "link")
                            .font(.headline)
                            .foregroundStyle(Color.kidsInk)

                        Spacer()

                        Text(profile.demoPairCode)
                            .font(.headline.monospaced())
                            .foregroundStyle(Color.kidsCoral)
                    }

                    Text(store.readyToPairSummary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text(store.readyToPairSummary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: "Good morning"
        case 12..<17: "Good afternoon"
        case 17..<22: "Good evening"
        default: "Good night"
        }
    }
}
