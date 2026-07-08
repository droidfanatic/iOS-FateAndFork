import Foundation

enum Constants {
    static var apiBaseURL: URL {
        #if DEBUG
        return debugBaseURL
        #else
        return URL(string: "https://dayceeduncan.com")!
        #endif
    }

    private static let debugBaseURL = URL(string: "https://dayceeduncan.com")!
}
