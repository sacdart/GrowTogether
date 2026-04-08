import SwiftUI

struct KidsContentView: View {
    @Environment(KidsAppStore.self) private var store

    var body: some View {
        Group {
            if store.profile == nil {
                KidsOnboardingView()
            } else {
                KidsAppShellView()
            }
        }
        .animation(.snappy, value: store.profile != nil)
    }
}

private struct KidsAppShellView: View {
    @Environment(KidsAppStore.self) private var store

    private var activeTab: Binding<KidsTab> {
        Binding(
            get: { store.activeTab },
            set: { store.activeTab = $0 }
        )
    }

    var body: some View {
        TabView(selection: activeTab) {
            KidsHomeView()
                .tabItem { Label("Home", systemImage: "sparkles") }
                .tag(KidsTab.home)

            KidsAdventureView()
                .tabItem { Label("Play", systemImage: "gamecontroller.fill") }
                .tag(KidsTab.play)

            KidsRoutineView()
                .tabItem { Label("Routines", systemImage: "checklist.checked") }
                .tag(KidsTab.routines)

            KidsRewardsView()
                .tabItem { Label("Rewards", systemImage: "star.circle.fill") }
                .tag(KidsTab.rewards)

            KidsProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }
                .tag(KidsTab.profile)
        }
        .tint(.kidsCoral)
    }
}
