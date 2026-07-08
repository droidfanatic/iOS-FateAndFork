import SwiftUI

@main
struct FoodSpinnerApp: App {
    @StateObject private var container = AppContainer()

    var body: some Scene {
        WindowGroup {
            AppRouter()
                .environmentObject(container)
        }
    }
}
