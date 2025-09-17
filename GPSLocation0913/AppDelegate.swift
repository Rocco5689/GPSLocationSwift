import UIKit
import CoreLocation

class AppDelegate: NSObject, UIApplicationDelegate, CLLocationManagerDelegate {
    let locationManager = CLLocationManager()
    var lastSendTime: Date?
    var backgroundTask: UIBackgroundTaskIdentifier = .invalid

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        locationManager.delegate = self
        locationManager.requestAlwaysAuthorization() // Request "Always" permission
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.pausesLocationUpdatesAutomatically = false // Don't pause in background
        //locationManager.distanceFilter = 10 // Update every ~10 meters
        locationManager.startUpdatingLocation() // Start continuous updates
        return true
    }

    // MARK: - CLLocationManagerDelegate
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        // Throttle to every minute
        if let lastTime = lastSendTime, Date().timeIntervalSince(lastTime) < 6 {
            return
        }
        lastSendTime = Date()
        
        // Register background task
        backgroundTask = UIApplication.shared.beginBackgroundTask {
            self.endBackgroundTask()
        }
        
        sendLocationToServer(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude)
    }

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        if status == .authorizedAlways {
            locationManager.startUpdatingLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }

    // MARK: - REST API Call
    func sendLocationToServer(latitude: Double, longitude: Double) {
        let url = URL(string: "https://flextest5601fa.azurewebsites.net/api/http1")! // Replace with your actual endpoint
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "lat": latitude,
            "long": longitude,
            "timestamp": Date().timeIntervalSince1970
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Send error: \(error.localizedDescription)")
            } else if let httpResponse = response as? HTTPURLResponse {
                print("Send status: \(httpResponse.statusCode)")
            }
            self.endBackgroundTask()
        }
        task.resume()
    }

    func endBackgroundTask() {
        if backgroundTask != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTask)
            backgroundTask = .invalid
        }
    }
}
