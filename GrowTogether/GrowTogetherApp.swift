import SwiftUI

@main
struct GrowGuideApp: App {
    @StateObject private var viewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            if viewModel.isOnboarded {
                ContentView()
                    .environmentObject(viewModel)
            } else {
                OnboardingView()
                    .environmentObject(viewModel)
            }
        }
    }
}
