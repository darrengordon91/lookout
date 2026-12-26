import CoreLocation
import SwiftUI

final class LocationModel: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var location: CLLocation?
    @Published var heading: Double?
    @Published var status: CLAuthorizationStatus = .notDetermined
    /// Called for every new position, on screen or not
    var moved: ((CLLocation) -> Void)?
    /// Keep going with the screen off. The phone shows its own sign while this is on.
    @Published var pocket = false {
        didSet {
            manager.allowsBackgroundLocationUpdates = pocket
            manager.showsBackgroundLocationIndicator = pocket
            manager.pausesLocationUpdatesAutomatically = !pocket
            if pocket { start() }
        }
    }
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.headingFilter = 3
        manager.activityType = .fitness
        status = manager.authorizationStatus
        #if DEBUG
        NotificationCenter.default.addObserver(forName: .init("pretend"), object: nil, queue: .main) { [weak self] note in if let spot = note.object as? CLLocation { self?.set(spot) } }
        #endif
    }

    private func set(_ latest: CLLocation) { location = latest; moved?(latest) }

    func start() {
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else {
            manager.startUpdatingLocation()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        status = manager.authorizationStatus
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            manager.startUpdatingLocation()
            manager.startUpdatingHeading()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let latest = locations.last, latest.horizontalAccuracy >= 0 { set(latest) }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        if newHeading.headingAccuracy >= 0, newHeading.trueHeading >= 0 { heading = newHeading.trueHeading }
    }

    /// Degrees to turn from the way the phone points, for an arrow on screen.
    func relativeBearing(to coordinate: CLLocationCoordinate2D) -> Double? {
        guard let here = location, let heading else { return nil }
        return HorizonModel.bearing(here.coordinate, coordinate) * 180 / .pi - heading
    }

    func distanceText(to coordinate: CLLocationCoordinate2D) -> String? {
        guard let here = location else { return nil }
        let metres = here.distance(from: CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude))
        if metres < 1000 { return "\(Int((metres / 10).rounded()) * 10) m" }
        return String(format: "%.1f km", metres / 1000)
    }
}
