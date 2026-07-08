import Testing
import CoreLocation
@testable import FoodSpinner

@MainActor
struct HomeViewModelTests {

    private func makeSUT(
        restaurants: [Restaurant] = [.placeholder]
    ) -> (viewModel: HomeViewModel, mockService: MockRestaurantService) {
        let mockService = MockRestaurantService()
        mockService.restaurantsToReturn = restaurants
        let mockLocation = MockLocationService()
        let viewModel = HomeViewModel(restaurantService: mockService, locationService: mockLocation)
        return (viewModel, mockService)
    }

    @Test func fetchRestaurants_populatesRestaurantsOnSuccess() async {
        let (sut, _) = makeSUT(restaurants: [.placeholder])
        sut.locationText = "Fort Worth, TX"
        await sut.searchLocation()

        #expect(sut.restaurants.count == 1)
        #expect(sut.restaurants.first?.name == "Sonic")
    }

    @Test func fetchRestaurants_setsErrorMessageOnFailure() async {
        let (sut, mockService) = makeSUT()
        mockService.fetchError = NetworkError.server(message: "Boom", statusCode: 500)
        sut.locationText = "Fort Worth, TX"
        await sut.searchLocation()

        #expect(sut.apiError == "Boom")
        #expect(sut.restaurants.isEmpty)
    }

    @Test func filteredRestaurants_excludesVetoedRestaurants() async {
        let a = makeRestaurant(id: 1, cuisine: "Burger", distanceMiles: 0.5)
        let b = makeRestaurant(id: 2, cuisine: "Pizza", distanceMiles: 0.5)
        let (sut, _) = makeSUT(restaurants: [a, b])
        sut.locationText = "x"
        await sut.searchLocation()

        sut.veto(1)

        #expect(sut.filteredRestaurants.map(\.id) == [2])
    }

    @Test func filteredRestaurants_appliesCuisineFilter() async {
        let burger = makeRestaurant(id: 1, cuisine: "Burger", distanceMiles: 0.5)
        let pizza = makeRestaurant(id: 2, cuisine: "Pizza", distanceMiles: 0.5)
        let (sut, _) = makeSUT(restaurants: [burger, pizza])
        sut.locationText = "x"
        await sut.searchLocation()

        sut.toggleCuisine(Cuisine(stringLiteral: "Pizza"))

        #expect(sut.filteredRestaurants.map(\.id) == [2])
    }

    @Test func filteredRestaurants_appliesDistanceFilter() async {
        let near = makeRestaurant(id: 1, cuisine: "Burger", distanceMiles: 0.3)
        let far = makeRestaurant(id: 2, cuisine: "Burger", distanceMiles: 1.5)
        let (sut, _) = makeSUT(restaurants: [near, far])
        sut.locationText = "x"
        await sut.searchLocation()
        await sut.distanceChanged(to: .halfMile)

        #expect(sut.filteredRestaurants.map(\.id) == [1])
    }

    @Test func distanceChanged_refetchesWithNewRadius() async {
        let (sut, mockService) = makeSUT()
        sut.locationText = "x"
        await sut.searchLocation()
        await sut.distanceChanged(to: .oneMile)

        #expect(mockService.lastFetchRadius == DistanceOption.oneMile.radiusMeters)
        #expect(mockService.fetchCallCount == 2) // initial search + distance change
    }

    @Test func spin_pickesIndexWithinBoundsAndSetsSpinningTrue() async {
        let items = (0..<5).map { makeRestaurant(id: $0, cuisine: "Burger", distanceMiles: 0.2) }
        let (sut, _) = makeSUT(restaurants: items)
        sut.locationText = "x"
        await sut.searchLocation()

        sut.spin()

        #expect(sut.spinning == true)
        #expect(sut.hasSpun == true)
        #expect((0..<items.count).contains(sut.targetIndex))
    }

    @Test func spinCompleted_setsWinnerAndMakesResultVisible() async {
        let items = [makeRestaurant(id: 1, cuisine: "Burger", distanceMiles: 0.2)]
        let (sut, _) = makeSUT(restaurants: items)
        sut.locationText = "x"
        await sut.searchLocation()

        sut.spin()
        sut.spinCompleted()

        #expect(sut.spinning == false)
        #expect(sut.winner?.id == 1)
        #expect(sut.resultVisible == true)
    }

    @Test func veto_clearsWinnerIfVetoedRestaurantWasTheWinner() async {
        let items = [makeRestaurant(id: 1, cuisine: "Burger", distanceMiles: 0.2)]
        let (sut, _) = makeSUT(restaurants: items)
        sut.locationText = "x"
        await sut.searchLocation()
        sut.spin()
        sut.spinCompleted()

        sut.veto(1)

        #expect(sut.winner == nil)
        #expect(sut.resultVisible == false)
    }

    private func makeRestaurant(id: Int, cuisine: String, distanceMiles: Double) -> Restaurant {
        Restaurant(
            id: id,
            name: "Restaurant \(id)",
            cuisine: Cuisine(stringLiteral: cuisine),
            address: nil,
            hours: nil,
            phone: nil,
            website: nil,
            coordinate: Restaurant.Coordinate(latitude: 32.75, longitude: -97.33),
            distanceMiles: distanceMiles
        )
    }
}
