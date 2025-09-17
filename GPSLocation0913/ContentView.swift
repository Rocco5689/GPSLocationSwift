import SwiftUI
import CoreLocation

struct ContentView: View {
    @StateObject private var locationManager = LocationManager()
    @State private var waitSeconds: String = "60"  // Default 60 seconds
    @State private var sliderValue: Double = 60.0
    
    var body: some View {
        VStack(spacing: 20) {
            Text("GPS Location Tracker")
                .font(.title)
                .padding()
            
            Text("Set background update interval (seconds):")
                .font(.headline)
            
            // Text field for precise input
            TextField("Enter seconds (e.g., 30)", text: $waitSeconds)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.numberPad)
                .onChange(of: waitSeconds) { newValue in
                    if let value = Double(newValue), value > 0 {
                        sliderValue = value
                        locationManager.updateInterval(value)
                    }
                }
                .padding(.horizontal)
            
            // Slider for quick adjustment
            HStack {
                Text("Min: 10s")
                Slider(value: $sliderValue, in: 10...300, step: 10) { _ in
                    waitSeconds = String(format: "%.0f", sliderValue)
                    locationManager.updateInterval(sliderValue)
                }
                Text("Max: 5min")
            }
            .padding(.horizontal)
            
            Button("Start Background Tracking") {
                if let seconds = Double(waitSeconds), seconds > 0 {
                    locationManager.startTracking(intervalSeconds: seconds)
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(Double(waitSeconds) == nil || locationManager.isTracking)
            
            Button("Stop Tracking") {
                locationManager.stopTracking()
            }
            .buttonStyle(.bordered)
            .disabled(!locationManager.isTracking)
            
            if let lastLocation = locationManager.lastLocation {
                Text("Last Location: \(lastLocation.coordinate.latitude), \(lastLocation.coordinate.longitude)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .onAppear {
            locationManager.requestPermissions()
        }
    }
}

#Preview {
    ContentView()
}
