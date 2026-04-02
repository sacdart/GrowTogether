import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: AppViewModel

    var body: some View {
        TabView(selection: $vm.activeTab) {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(AppTab.home)

            DiscoverView()
                .tabItem { Label("Discover", systemImage: "play.rectangle.fill") }
                .tag(AppTab.discover)

            SessionView()
                .tabItem { Label("Watch", systemImage: "sparkles.tv.fill") }
                .tag(AppTab.session)

            ProgressView()
                .tabItem { Label("Progress", systemImage: "chart.bar.fill") }
                .tag(AppTab.progress)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(AppTab.settings)
        }
        .tint(.teal)
    }
}
