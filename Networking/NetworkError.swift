import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case server(message: String?, statusCode: Int)
    case decodingFailed(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL was invalid."
        case .invalidResponse:
            return "Received an unexpected response from the server."
        case .server(let message, let statusCode):
            return message ?? "Something went wrong (status \(statusCode))."
        case .decodingFailed:
            return "Couldn't read the server's response."
        }
    }
}
