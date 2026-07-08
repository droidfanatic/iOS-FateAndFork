import SwiftUI
import Combine

struct AppRouter: View {
    @EnvironmentObject private var container: AppContainer

    var body: some View {
        NavigationStack {
            HomeView(viewModel: container.makeHomeViewModel())
        }
    }
}
