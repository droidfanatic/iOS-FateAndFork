import Foundation
import Combine

final class AppContainer: ObservableObject {

    // MARK: - Networking
    let apiClient: APIClient

    // MARK: - Services
    let restaurantService: RestaurantService
    let locationService: LocationService

    init() {
        let apiClient = APIClient(baseURL: Constants.apiBaseURL)
        self.apiClient = apiClient
        self.restaurantService = RestaurantService(apiClient: apiClient)
        self.locationService = LocationService()
    }

    // MARK: - ViewModel Factories

    @MainActor
    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(
            restaurantService: restaurantService,
            locationService: locationService
        )
    }
}
