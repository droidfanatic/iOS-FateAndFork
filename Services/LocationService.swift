import Foundation
import CoreLocation

protocol LocationServicing {
    func currentLocation() async throws -> CLLocationCoordinate2D
}

final class LocationService: NSObject, LocationServicing {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocationCoordinate2D, Error>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func currentLocation() async throws -> CLLocationCoordinate2D {
        guard continuation == nil else {
            throw LocationError.requestAlreadyInProgress
        }

        let status = manager.authorizationStatus

        switch status {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            throw LocationError.permissionDenied
        case .authorizedWhenInUse, .authorizedAlways:
            break
        @unknown default:
            break
        }

        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            if status == .authorizedWhenInUse || status == .authorizedAlways {
                manager.requestLocation()
            }
        }
    }
}

extension LocationService: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            continuation?.resume(throwing: LocationError.permissionDenied)
            continuation = nil
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        continuation?.resume(returning: location.coordinate)
        continuation = nil
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        continuation?.resume(throwing: LocationError.fetchFailed(error))
        continuation = nil
    }
}

enum LocationError: LocalizedError {
    case permissionDenied
    case fetchFailed(Error)
    case requestAlreadyInProgress

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Location access is denied. Enable it in Settings to use your current location."
        case .fetchFailed:
            return "Couldn't get your location. Try entering it manually."
        case .requestAlreadyInProgress:
            return "Already looking up your location — one sec."
        }
    }
}
