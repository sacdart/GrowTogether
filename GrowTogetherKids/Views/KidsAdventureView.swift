import SwiftUI

struct KidsAdventureView: View {
    @Environment(KidsAppStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    reminderCard

                    if store.isScreenTimeDone {
                        allDoneSection
                    } else {
                        choiceSection
                    }
                }
                .padding(20)
            }
            .background(Color.kidsPaper.ignoresSafeArea())
            .navigationTitle("Play")
        }
    }

    private var reminderCard: some View {
        KidsPanel(
            title: store.screenTimeStage.headline,
            subtitle: store.screenTimeStage.summary
        ) {
            VStack(alignment: .leading, spacing: 12) {
                Label("Now: \(store.screenTimeStage.nowText)", systemImage: store.screenTimeStage.systemImage)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(store.screenTimeStage.theme.tint)

                Text(nextReminderText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var choiceSection: some View {
        KidsPanel(
            title: "Choose one of three",
            subtitle: "No endless scrolling. Just a small, safe set."
        ) {
            VStack(spacing: 14) {
                ForEach(store.curatedAdventureChoices) { adventure in
                    KidsPrimaryChoiceCard(
                        title: adventure.title,
                        subtitle: adventure.summary,
                        detail: "\(adventure.durationMinutes) minutes • +\(adventure.starReward) stars",
                        systemImage: adventure.systemImage,
                        tint: adventure.theme.tint,
                        actionTitle: "Play \(adventure.title)"
                    ) {
                        store.launchAdventure(adventure)
                    }
                }

                if store.adventures.count > 3 {
                    Button("Show 3 different choices") {
                        store.cycleAdventureChoices()
                    }
                    .buttonStyle(.bordered)
                    .tint(.kidsOcean)
                }
            }
        }
    }

    private var allDoneSection: some View {
        KidsPanel(
            title: "All done for now",
            subtitle: "The next step is off-screen and easy to understand."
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

                Button("Start a new screen plan") {
                    store.resetScreenTimePlan()
                }
                .buttonStyle(.borderedProminent)
                .tint(.kidsCoral)
            }
        }
    }

    private var nextReminderText: String {
        switch store.screenTimeStage {
        case .pickOne:
            "Next: one last pick, then \(store.transitionRoutine.title)."
        case .lastOne:
            "Next: wave bye-bye to the screen, then \(store.transitionRoutine.title)."
        case .allDone:
            "Next: \(store.transitionRoutine.title)."
        }
    }
}
