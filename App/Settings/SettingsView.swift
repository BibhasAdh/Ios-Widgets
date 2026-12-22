import SwiftUI
import CoreLocation
import WidgetKit

struct SettingsView: View {
    @EnvironmentObject private var location: LocationHelper

    @State private var use24Hour = SharedSettings.use24Hour
    @State private var useCelsius = SharedSettings.useCelsius
    @State private var useCurrentLocation = SharedSettings.useCurrentLocation
    @State private var city = SharedSettings.fallbackCity
    @State private var cityQuery = ""
    @State private var searching = false
    @State private var searchMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Clock") {
                    Toggle("24-hour time", isOn: $use24Hour)
                }

                Section {
                    Toggle("Celsius", isOn: $useCelsius)
                    Toggle("Use my location", isOn: $useCurrentLocation)
                    if useCurrentLocation {
                        locationRow
                    }
                } header: {
                    Text("Weather")
                } footer: {
                    Text("Weather data by Open-Meteo.com.")
                }

                Section {
                    if let city {
                        LabeledContent("City", value: city.name)
                    }
                    HStack {
                        TextField("Search a city", text: $cityQuery)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .onSubmit(searchCity)
                        if searching {
                            ProgressView()
                        } else {
                            Button("Set", action: searchCity)
                                .disabled(cityQuery.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }
                    if let searchMessage {
                        Text(searchMessage).font(.footnote).foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Fallback city")
                } footer: {
                    Text("Used when location is off or unavailable.")
                }

                Section {
                    Button {
                        WidgetCenter.shared.reloadAllTimelines()
                    } label: {
                        Label("Refresh all widgets", systemImage: "arrow.clockwise")
                    }
                }
            }
            .navigationTitle("Settings")
            .onChange(of: use24Hour) { _, value in
                SharedSettings.use24Hour = value
                WidgetCenter.shared.reloadAllTimelines()
            }
            .onChange(of: useCelsius) { _, value in
                SharedSettings.useCelsius = value
                WidgetCenter.shared.reloadTimelines(ofKind: "WeatherWidget")
            }
            .onChange(of: useCurrentLocation) { _, value in
                SharedSettings.useCurrentLocation = value
                if value { location.request() }
                WidgetCenter.shared.reloadTimelines(ofKind: "WeatherWidget")
            }
        }
    }

    @ViewBuilder
    private var locationRow: some View {
        switch location.status {
        case .authorizedAlways, .authorizedWhenInUse:
            LabeledContent("Location", value: location.placeName ?? "Allowed")
        case .denied, .restricted:
            Button("Location is off — open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        default:
            Button("Allow location") { location.request() }
        }
    }

    private func searchCity() {
        let query = cityQuery.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return }
        searching = true
        searchMessage = nil
        Task {
            do {
                if let place = try await WeatherClient.geocode(city: query) {
                    SharedSettings.fallbackCity = place
                    city = place
                    cityQuery = ""
                    WidgetCenter.shared.reloadTimelines(ofKind: "WeatherWidget")
                } else {
                    searchMessage = "No city found for \"\(query)\"."
                }
            } catch {
                searchMessage = "Couldn't search right now. Check your connection."
            }
            searching = false
        }
    }
}

/// Asks for location and saves the latest one for the weather widget.
final class LocationHelper: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var status: CLAuthorizationStatus = .notDetermined
    @Published var placeName: String? = SharedSettings.lastLocation?.name

    private let manager = CLLocationManager()

    override init() {
        super.init()
        status = manager.authorizationStatus
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func request() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        default:
            break
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let newStatus = manager.authorizationStatus
        DispatchQueue.main.async { self.status = newStatus }
        if newStatus == .authorizedAlways || newStatus == .authorizedWhenInUse {
            manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        CLGeocoder().reverseGeocodeLocation(location) { placemarks, _ in
            let name = placemarks?.first?.locality ?? "Current Location"
            SharedSettings.lastLocation = SavedPlace(name: name,
                                                     latitude: location.coordinate.latitude,
                                                     longitude: location.coordinate.longitude)
            DispatchQueue.main.async {
                self.placeName = name
                WidgetCenter.shared.reloadTimelines(ofKind: "WeatherWidget")
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}
