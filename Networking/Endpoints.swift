import Foundation

enum Endpoints {
    case restaurants(lat: Double, lon: Double, radiusMeters: Double)
    case geocode(query: String)

    var path: String {
        switch self {
        case .restaurants:
            return "/api/restaurants"
        case .geocode:
            return "/api/restaurants/geocode"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .restaurants, .geocode:
            return .get
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .restaurants(let lat, let lon, let radiusMeters):
            return [
                URLQueryItem(name: "lat", value: String(lat)),
                URLQueryItem(name: "lon", value: String(lon)),
                URLQueryItem(name: "radius", value: String(Int(radiusMeters)))
            ]
        case .geocode(let query):
            return [URLQueryItem(name: "q", value: query)]
        }
    }
}
