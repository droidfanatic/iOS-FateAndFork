import Foundation
import CoreLocation

struct Restaurant: Identifiable, Hashable {
    let id: Int
    let name: String
    let cuisine: Cuisine
    let address: String?
    let hours: String?
    let phone: String?
    let website: URL?
    let coordinate: Coordinate
    let distanceMiles: Double

    struct Coordinate: Hashable {
        let latitude: Double
        let longitude: Double

        var clLocation: CLLocation {
            CLLocation(latitude: latitude, longitude: longitude)
        }
    }
}

extension Restaurant {
    static let placeholder = Restaurant(
        id: 1244766919,
        name: "Sonic",
        cuisine: .burger,
        address: "470 FM 156 South Haslet",
        hours: "Mo-Th 06:00-23:00; Fr-Sa 06:00-24:00; Su 08:00-23:00",
        phone: "+1 817-439-8589",
        website: URL(string: "https://locations.sonicdrivein.com/tx/haslet/470-fm-156-south.html"),
        coordinate: Coordinate(latitude: 32.9688305, longitude: -97.3531819),
        distanceMiles: 0.78
    )
}
