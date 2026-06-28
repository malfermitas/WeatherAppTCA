import Foundation
import CoreLocation
import ComposableArchitecture

@DependencyClient
struct LocationClient {
    var requestLocation: @Sendable () async throws -> (latitude: Double, longitude: Double)
}

private final class LocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<(latitude: Double, longitude: Double), Error>?
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    func requestLocation() async throws -> (latitude: Double, longitude: Double) {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            
            let status = manager.authorizationStatus
            switch status {
            case .notDetermined:
                manager.requestWhenInUseAuthorization()
            case .restricted, .denied:
                continuation.resume(throwing: URLError(.resourceUnavailable))
            case .authorizedAlways, .authorizedWhenInUse:
                manager.requestLocation()
            @unknown default:
                continuation.resume(throwing: URLError(.unknown))
            }
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        print("DEBUG: Location authorization changed: \(status.rawValue)") // Add this

        if status == .authorizedAlways || status == .authorizedWhenInUse {
            manager.requestLocation()
        } else if status == .denied || status == .restricted {
            continuation?.resume(throwing: URLError(.resourceUnavailable))
            continuation = nil
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        continuation?.resume(returning: (location.coordinate.latitude, location.coordinate.longitude))
        continuation = nil
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("DEBUG: Location manager failed with error: \(error)") 
        continuation?.resume(throwing: error)
        continuation = nil
    }
}

extension LocationClient: DependencyKey {
    static let liveValue: Self = {
        let manager = LocationManager()
        return Self(
            requestLocation: {
                try await manager.requestLocation()
            }
        )
    }()
    
    static let mockValue = Self(
        requestLocation: {
            (53.9006, 27.5590) // Minsk as default
        }
    )
}

extension DependencyValues {
    var locationClient: LocationClient {
        get { self[LocationClient.self] }
        set { self[LocationClient.self] = newValue }
    }
}
