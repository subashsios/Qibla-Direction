//
//  ContentView.swift
//  QiblaCompassPod
//
//  Created by Apple  on 14/08/25.
//
import SwiftUI
import CoreLocation
import CoreMotion
import Adhan // CocoaPod library

// MARK: - Location Manager
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var location: CLLocationCoordinate2D?

    override init() {
        super.init()
        manager.delegate = self
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
        manager.startUpdatingHeading()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        self.location = loc.coordinate
    }
}

// MARK: - Compass Heading Manager
class CompassManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var heading: Double = 0.0

    override init() {
        super.init()
        manager.delegate = self
        manager.startUpdatingHeading()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        heading = newHeading.magneticHeading // 0-360 degrees
    }
}

// MARK: - Qibla Compass View
struct QiblaCompassView: View {
    @StateObject private var locationManager = LocationManager()
    @StateObject private var compassManager = CompassManager()

    var body: some View {
        VStack {
            if let loc = locationManager.location {
                // Qibla Direction using Adhan
                let coordinates = Coordinates(latitude: loc.latitude, longitude: loc.longitude)
                let qiblaDirection = Qibla(coordinates: coordinates).direction // degrees from North
                
                // Adjust rotation
                let rotationAngle = qiblaDirection - compassManager.heading
                
                Spacer()
                Text("Qibla Direction")
                    .font(.title2)
                    .padding(.bottom, 20)
                
                Image(systemName: "location.north.line.fill")
                    .resizable()
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(rotationAngle))
                    .animation(.easeInOut(duration: 0.2), value: rotationAngle)
                
                Text("Qibla: \(Int(qiblaDirection))°")
                    .font(.headline)
                    .padding(.top, 20)
                
                Text("Heading: \(Int(compassManager.heading))°")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Spacer()
            } else {
                Text("Getting location...")
                    .foregroundColor(.gray)
            }
        }
        .padding()
    }
}

// MARK: - Preview
struct QiblaCompassView_Previews: PreviewProvider {
    static var previews: some View {
        QiblaCompassView()
    }
}
