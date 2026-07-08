import Foundation
import CoreLocation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {

    // MARK: - Location
    @Published var locationText: String = ""
    @Published private(set) var coordinate: CLLocationCoordinate2D?
    @Published private(set) var isLocating: Bool = false
    @Published var locationError: String?

    // MARK: - Restaurants
    @Published private(set) var restaurants: [Restaurant] = []
    @Published private(set) var isLoadingRestaurants: Bool = false
    @Published var apiError: String?

    // MARK: - Filters
    @Published var selectedCuisines: Set<Cuisine> = []
    @Published var selectedDistance: DistanceOption = .any

    // MARK: - Vetoes
    @Published private(set) var vetoedIDs: Set<Int> = []

    // MARK: - Spin state
    @Published private(set) var spinning: Bool = false
    @Published private(set) var targetIndex: Int = 0
    @Published private(set) var winner: Restaurant?
    @Published private(set) var resultVisible: Bool = false
    @Published private(set) var hasSpun: Bool = false

    private let restaurantService: RestaurantServicing
    private let locationService: LocationServicing

    init(restaurantService: RestaurantServicing, locationService: LocationServicing) {
        self.restaurantService = restaurantService
        self.locationService = locationService
    }

    // MARK: - Derived state

    var availableCuisines: [Cuisine] {
        Array(Set(restaurants.map(\.cuisine))).sorted { $0.displayName < $1.displayName }
    }

    var isAllCuisines: Bool { selectedCuisines.isEmpty }

    var filteredRestaurants: [Restaurant] {
        restaurants.filter { restaurant in
            guard !vetoedIDs.contains(restaurant.id) else { return false }
            guard isAllCuisines || selectedCuisines.contains(restaurant.cuisine) else { return false }
            guard restaurant.distanceMiles <= selectedDistance.maxMiles else { return false }
            return true
        }
    }

    var canSpin: Bool {
        !spinning && !filteredRestaurants.isEmpty && !isLoadingRestaurants
    }

    // MARK: - Location actions

    func useCurrentLocation() async {
        isLocating = true
        locationError = nil
        defer { isLocating = false }

        do {
            let coord = try await locationService.currentLocation()
            locationText = String(format: "%.4f, %.4f", coord.latitude, coord.longitude)
            coordinate = coord
            await fetchRestaurants()
        } catch {
            locationError = "Couldn't get your location. Try entering it manually."
        }
    }

    func searchLocation() async {
        let query = locationText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }

        isLocating = true
        locationError = nil
        defer { isLocating = false }

        do {
            coordinate = try await restaurantService.geocode(query: query)
            await fetchRestaurants()
        } catch {
            locationError = error.localizedDescription
        }
    }

    // MARK: - Fetching

    func fetchRestaurants() async {
        guard let coordinate else { return }

        isLoadingRestaurants = true
        apiError = nil
        selectedCuisines = []
        vetoedIDs = []
        winner = nil
        resultVisible = false
        defer { isLoadingRestaurants = false }

        do {
            restaurants = try await restaurantService.fetchRestaurants(
                lat: coordinate.latitude,
                lon: coordinate.longitude,
                radiusMeters: selectedDistance.radiusMeters
            )
        } catch {
            apiError = error.localizedDescription
        }
    }

    func distanceChanged(to option: DistanceOption) async {
        selectedDistance = option
        await fetchRestaurants()
    }

    // MARK: - Filters

    func toggleCuisine(_ cuisine: Cuisine?) {
        guard let cuisine else {
            selectedCuisines = []
            return
        }
        if selectedCuisines.contains(cuisine) {
            selectedCuisines.remove(cuisine)
        } else {
            selectedCuisines.insert(cuisine)
            if selectedCuisines.count == availableCuisines.count {
                selectedCuisines = []
            }
        }
    }

    // MARK: - Spin

    func spin() {
        guard canSpin else { return }
        resultVisible = false
        winner = nil
        targetIndex = Int.random(in: 0..<filteredRestaurants.count)
        spinning = true
        hasSpun = true
    }

    func spinCompleted() {
        spinning = false
        winner = filteredRestaurants[safe: targetIndex]
        resultVisible = true
    }

    // MARK: - Veto

    func veto(_ id: Int) {
        vetoedIDs.insert(id)
        if winner?.id == id {
            winner = nil
            resultVisible = false
        }
    }
}

enum DistanceOption: CaseIterable, Hashable {
    case any, halfMile, oneMile, twoMiles

    var label: String {
        switch self {
        case .any: return "Any"
        case .halfMile: return "< 0.5 mi"
        case .oneMile: return "< 1 mi"
        case .twoMiles: return "< 2 mi"
        }
    }

    var radiusMeters: Double {
        switch self {
        case .any: return 1500
        case .halfMile: return 800
        case .oneMile: return 1600
        case .twoMiles: return 3200
        }
    }

    var maxMiles: Double {
        switch self {
        case .any: return .infinity
        case .halfMile: return 0.5
        case .oneMile: return 1
        case .twoMiles: return 2
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
