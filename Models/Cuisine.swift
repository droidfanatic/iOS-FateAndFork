import Foundation

struct Cuisine: Hashable {
    let rawValue: String

    var displayName: String {
        rawValue
            .replacingOccurrences(of: "_", with: " ")
    }
}

extension Cuisine: Codable {
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        rawValue = try container.decode(String.self)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

extension Cuisine: ExpressibleByStringLiteral {
    init(stringLiteral value: String) {
        self.rawValue = value
    }
}

extension Cuisine {
    static let burger: Cuisine = "Burger"
    static let pizza: Cuisine = "Pizza"
    static let coffeeShop: Cuisine = "Coffee_Shop"
    static let donut: Cuisine = "Donut"
}
