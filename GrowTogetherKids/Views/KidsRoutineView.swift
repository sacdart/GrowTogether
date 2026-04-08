import SwiftUI

struct KidsRoutineView: View {
    @Environment(KidsAppStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    KidsPanel(
                        title: "Daily routine wins",
                        subtitle: "Tap a mission when it is done. Every win adds stars."
                    ) {
                        VStack(spacing: 12) {
                            ForEach(store.routines) { routine in
                                KidsSelectableCard(
                                    title: routine.title,
                                    subtitle: "\(routine.bestTime) • +\(routine.starReward) stars",
                                    systemImage: routine.systemImage,
                                    tint: .kidsMint,
                                    isSelected: store.completedRoutineIDs.contains(routine.id)
                                ) {
                                    store.toggleRoutine(routine)
                                }
                            }
                        }
                    }

                    KidsPanel(
                        title: "Why this matters",
                        subtitle: "These small habits help the child app make sense on its own while still fitting the parent app vision later."
                    ) {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Children can use the app without waiting for an account link.", systemImage: "figure.child")
                            Label("Parents can later see shared progress through pairing or sign-in.", systemImage: "person.2.fill")
                            Label("The demo already shows routines, streaks, and rewards locally.", systemImage: "checkmark.seal.fill")
                        }
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }
                }
                .padding(20)
            }
            .background(Color.kidsPaper.ignoresSafeArea())
            .navigationTitle("Routines")
        }
    }
}
