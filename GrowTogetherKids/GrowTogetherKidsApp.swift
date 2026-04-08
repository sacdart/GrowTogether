import SwiftUI

@main
struct GrowTogetherKidsApp: App {
    @State private var store = KidsAppStore()

    var body: some Scene {
        WindowGroup {
            KidsContentView()
                .environment(store)
        }
    }
}
