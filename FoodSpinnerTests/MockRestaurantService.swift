import Foundation
import CoreLocation
@testable import FoodSpinner

final class MockRestaurantService: RestaurantServicing {
    var restaurantsToReturn: [Restaurant] = []
    var fetchError: Error?
    var geocodeResult: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 32.75, longitude: -97.33)
    var geocodeError: Error?

    private(set) var fetchCallCount = 0
    private(set) var lastFetchRadius: Double?
    private(set) var lastGeocodeQuery: String?

    func fetchRestaurants(lat: Double, lon: Double, radiusMeters: Double) async throws -> [Restaurant] {
        fetchCallCount += 1
        lastFetchRadius = radiusMeters
        if let fetchError { throw fetchError }
        return restaurantsToReturn
    }

    func geocode(query: String) async throws -> CLLocationCoordinate2D {
        lastGeocodeQuery = query
        if let geocodeError { throw geocodeError }
        return geocodeResult
    }
}

final class MockLocationService: LocationServicing {
    var coordinateToReturn: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 32.75, longitude: -97.33)
    var errorToThrow: Error?

    func currentLocation() async throws -> CLLocationCoordinate2D {
        if let errorToThrow { throw errorToThrow }
        return coordinateToReturn
    }
}
