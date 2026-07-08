import Foundation
import CoreLocation

protocol RestaurantServicing {
    func fetchRestaurants(lat: Double, lon: Double, radiusMeters: Double) async throws -> [Restaurant]
    func geocode(query: String) async throws -> CLLocationCoordinate2D
}

final class RestaurantService: RestaurantServicing {
    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func fetchRestaurants(
        lat: Double,
        lon: Double,
        radiusMeters: Double
    ) async throws -> [Restaurant] {
        let endpoint = Endpoints.restaurants(lat: lat, lon: lon, radiusMeters: radiusMeters)
        let response: RestaurantSearchResponse = try await apiClient.send(endpoint)
        return response.restaurants.map { $0.toDomain() }
    }

    func geocode(query: String) async throws -> CLLocationCoordinate2D {
        let endpoint = Endpoints.geocode(query: query)
        let response: GeocodeResponse = try await apiClient.send(endpoint)
        return CLLocationCoordinate2D(latitude: response.lat, longitude: response.lon)
    }
}
