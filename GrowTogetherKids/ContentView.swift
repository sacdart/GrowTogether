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
                .tabItem { Label("Today", systemImage: "sun.max.fill") }
                .tag(KidsTab.home)

            KidsAdventureView()
                .tabItem { Label("Play", systemImage: "play.circle.fill") }
                .tag(KidsTab.play)

            KidsRewardsView()
                .tabItem { Label("My Stars", systemImage: "star.circle.fill") }
                .tag(KidsTab.rewards)
        }
        .tint(.kidsPlum)
        .toolbarBackground(Color.kidsShell, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}
