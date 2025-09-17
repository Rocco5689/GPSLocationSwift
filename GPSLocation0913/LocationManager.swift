//
//  LocationManager.swift
//  GPSLocation0913
//
//  Created by Matthew Cavallo on 9/16/25.
//

import CoreLocation
import Foundation

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var lastLocation: CLLocation?
    @Published var isTracking = false
    private var updateTimer: Timer?
    private var lastUpdateTime: Date = Date.distantPast
    
    override init() {
        super.init()
        manager.delegate = self
        manager.allowsBackgroundLocationUpdates = true
        manager.pausesLocationUpdatesAutomatically = false
        // Desired accuracy for battery efficiency in background
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    func requestPermissions() {
        manager.requestAlwaysAuthorization()  // For background
    }
    
    func updateInterval(_ seconds: Double) {
        // Optional: Update distance filter based on interval (approx. for time-to-distance)
        let assumedSpeed: Double = 1.4  // m/s (walking)
        manager.distanceFilter = max(10, seconds * assumedSpeed)
    }
    
    func startTracking(intervalSeconds: Double) {
        guard CLLocationManager.locationServicesEnabled() else { return }
        updateInterval(intervalSeconds)
        manager.startUpdatingLocation()
        // Throttle updates to exact interval using timer (for time-based control)
        updateTimer = Timer.scheduledTimer(withTimeInterval: intervalSeconds, repeats: true) { _ in
            if let location = self.lastLocation {
                print("Background update at \(Date()): \(location.coordinate.latitude), \(location.coordinate.longitude)")
                // Add your logging/alert/saving logic here
            }
        }
        isTracking = true
    }
    
    func stopTracking() {
        manager.stopUpdatingLocation()
        updateTimer?.invalidate()
        updateTimer = nil
        isTracking = false
    }
    
    // MARK: - CLLocationManagerDelegate
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        lastLocation = location
        // Only process if enough time has passed (backup to distanceFilter)
        let now = Date()
        if now.timeIntervalSince(lastUpdateTime) >= 5 {  // Min 5s to avoid spam
            lastUpdateTime = now
            // Process location (e.g., save to file, send to server)
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            break
        case .denied, .restricted:
            print("Location access denied")
        default:
            break
        }
    }
}
