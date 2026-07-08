import Testing
import Foundation
@testable import FoodSpinner
internal import _LocationEssentials

@Suite(.serialized)
struct RestaurantServiceTests {

    private func makeSUT(stubbedData: Data, statusCode: Int = 200) -> RestaurantService {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [StubURLProtocol.self]
        StubURLProtocol.stubbedData = stubbedData
        StubURLProtocol.stubbedStatusCode = statusCode
        let session = URLSession(configuration: config)
        let apiClient = APIClient(baseURL: URL(string: "https://example.com")!, session: session)
        return RestaurantService(apiClient: apiClient)
    }

    @Test func fetchRestaurants_decodesValidResponse() async throws {
        let json = """
        {
            "count": 1,
            "restaurants": [{
                "id": 123, "name": "Sonic", "cuisine": "Burger",
                "address": "470 FM 156", "hours": null, "phone": null,
                "website": null, "lat": 32.9, "lon": -97.3, "distance": 0.78
            }]
        }
        """.data(using: .utf8)!
        let sut = makeSUT(stubbedData: json)

        let restaurants = try await sut.fetchRestaurants(lat: 32.9, lon: -97.3, radiusMeters: 1500)
        let first = try #require(restaurants.first)

        #expect(restaurants.count == 1)
        #expect(first.name == "Sonic")
        #expect(first.cuisine.displayName == "Burger")
    }

    @Test func fetchRestaurants_throwsServerErrorOnFailureStatus() async {
        let errorJSON = #"{"error": "Something went wrong"}"#.data(using: .utf8)!
        let sut = makeSUT(stubbedData: errorJSON, statusCode: 500)

        await #expect(throws: NetworkError.self) {
            try await sut.fetchRestaurants(lat: 0, lon: 0, radiusMeters: 1000)
        }
    }

    @Test func geocode_decodesCoordinate() async throws {
        let json = #"{"lat": 32.9, "lon": -97.3}"#.data(using: .utf8)!
        let sut = makeSUT(stubbedData: json)

        let coordinate = try await sut.geocode(query: "Fort Worth, TX")

        #expect(coordinate.latitude == 32.9)
        #expect(coordinate.longitude == -97.3)
    }
}

final class StubURLProtocol: URLProtocol {
    static var stubbedData: Data = Data()
    static var stubbedStatusCode: Int = 200

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: Self.stubbedStatusCode,
            httpVersion: nil,
            headerFields: nil
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Self.stubbedData)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
