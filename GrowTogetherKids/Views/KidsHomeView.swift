import SwiftUI

struct KidsHomeView: View {
    @Environment(KidsAppStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    welcomeCard
                    screenTimeSection

                    if store.isScreenTimeDone {
                        afterScreenSection
                    } else {
                        pickOneSection
                    }
                }
                .padding(20)
            }
            .background(KidsPlayroomBackground())
            .navigationTitle("Today")
        }
    }

    private var welcomeCard: some View {
        HStack(spacing: 16) {
            avatarBadge

            VStack(alignment: .leading, spacing: 8) {
                Text(greeting)
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.92))

                Text(store.profile?.name ?? "Star Kid")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text(store.sparkleMessage)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.9))
            }

            Spacer(minLength: 0)
        }
        .padding(22)
        .background {
            ZStack {
                LinearGradient.kidsHero

                Circle()
                    .fill(Color.kidsCloud.opacity(0.18))
                    .frame(width: 120, height: 120)
                    .offset(x: -90, y: -38)

                KidsCloudPuff(tint: Color.kidsCloud.opacity(0.78))
                    .frame(width: 96, height: 48)
                    .offset(x: 118, y: 34)

                Image(systemName: "sparkles")
                    .font(.system(size: 28, weight: .black))
                    .foregroundStyle(Color.kidsCloud.opacity(0.82))
                    .offset(x: 122, y: -42)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .stroke(Color.kidsOutline, lineWidth: 3)
        }
    }

    private var avatarBadge: some View {
        let avatar = store.profile?.avatar ?? .fox

        return ZStack {
            Circle()
                .fill(Color.white.opacity(0.22))
                .frame(width: 86, height: 86)

            Image(systemName: avatar.systemImage)
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.white)
        }
        .overlay(
            Circle()
                .stroke(Color.kidsOutline, lineWidth: 3)
        )
    }

    private var screenTimeSection: some View {
        KidsScreenTimeStoryCard(
            stage: store.screenTimeStage,
            nowText: store.screenTimeStage.nowText,
            nextText: nextStepText,
            laterText: laterStepText,
            helperButtonTitle: store.isScreenTimeDone ? "Do \(store.transitionRoutine.title)" : nil,
            helperButtonTint: .kidsMint,
            helperDone: store.isTransitionRoutineDone,
            advanceAction: handleStoryAction,
            helperAction: store.isScreenTimeDone ? { store.completeTransitionRoutine() } : nil
        )
    }

    private var pickOneSection: some View {
        KidsPanel(
            title: "Play now",
            subtitle: "Start with one clear choice."
        ) {
            VStack(spacing: 14) {
                let primary = store.primaryAdventureChoice

                KidsPrimaryChoiceCard(
                    title: primary.title,
                    subtitle: "One short adventure.",
                    detail: "\(primary.durationMinutes) min • +\(primary.starReward) stars",
                    systemImage: primary.systemImage,
                    tint: primary.theme.tint,
                    actionTitle: "Play"
                ) {
                    store.launchAdventure(primary)
                    store.activeTab = .play
                }

                Button("See more choices") {
                    store.activeTab = .play
                }
                .buttonStyle(KidsOutlineButtonStyle(tint: .kidsOcean))
            }
        }
    }

    private var afterScreenSection: some View {
        KidsPanel(
            title: "Next real-world thing",
            subtitle: "One calm step makes the ending easier."
        ) {
            VStack(spacing: 14) {
                KidsSelectableCard(
                    title: store.transitionRoutine.title,
                    subtitle: store.transitionRoutine.summary,
                    systemImage: store.transitionRoutine.systemImage,
                    tint: .kidsMint,
                    isSelected: store.isTransitionRoutineDone
                ) {
                    store.completeTransitionRoutine()
                }

                Text("Later you can start a new short screen plan.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var nextStepText: String {
        switch store.screenTimeStage {
        case .pickOne, .lastOne:
            store.screenTimeStage.nextText
        case .allDone:
            "Do \(store.transitionRoutine.title)."
        }
    }

    private var laterStepText: String {
        switch store.screenTimeStage {
        case .pickOne, .lastOne:
            "Then it is time for \(store.transitionRoutine.title)."
        case .allDone:
            "Later you can come back for a new short plan."
        }
    }

    private func handleStoryAction() {
        if store.isScreenTimeDone {
            store.resetScreenTimePlan()
        } else {
            store.advanceScreenTimeStage()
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
