import SwiftUI

struct ContentView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        Group {
            if store.profile == nil {
                OnboardingView()
            } else {
                AppShellView()
            }
        }
        .animation(.snappy, value: store.profile != nil)
    }
}

private struct AppShellView: View {
    @Environment(AppStore.self) private var store

    private var activeTab: Binding<AppTab> {
        Binding(
            get: { store.activeTab },
            set: { store.activeTab = $0 }
        )
    }

    var body: some View {
        TabView(selection: activeTab) {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(AppTab.home)

            LibraryView()
                .tabItem { Label("Library", systemImage: "books.vertical.fill") }
                .tag(AppTab.library)

            SessionView()
                .tabItem { Label("Session", systemImage: "play.rectangle.on.rectangle.fill") }
                .tag(AppTab.session)

            InsightsView()
                .tabItem { Label("Insights", systemImage: "chart.bar.xaxis") }
                .tag(AppTab.insights)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(AppTab.settings)
        }
        .tint(.growPrimary)
    }
}
