import Foundation

struct RestaurantSearchResponse: Decodable {
    let count: Int
    let restaurants: [RestaurantDTO]
}

struct RestaurantDTO: Decodable {
    let id: Int
    let name: String
    let cuisine: Cuisine
    let address: String?
    let hours: String?
    let phone: String?
    let website: String?
    let lat: Double
    let lon: Double
    let distance: Double
}

extension RestaurantDTO {
    func toDomain() -> Restaurant {
        Restaurant(
            id: id,
            name: name,
            cuisine: cuisine,
            address: address,
            hours: hours,
            phone: phone,
            website: website.flatMap(URL.init(string:)),
            coordinate: Restaurant.Coordinate(latitude: lat, longitude: lon),
            distanceMiles: distance
        )
    }
}

struct GeocodeResponse: Decodable {
    let lat: Double
    let lon: Double
}
