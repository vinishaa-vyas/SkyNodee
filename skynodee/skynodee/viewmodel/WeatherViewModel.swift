import Foundation
import CoreLocation

class WeatherViewModel: NSObject, ObservableObject {
    @Published var city: String = ""
    @Published var weather: WeatherResponse?
    @Published var forecast: [Forecast] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let service = WeatherService()
    private let locationManager = CLLocationManager()

    override init() {
        super.init()
        locationManager.delegate = self
    }

    // MARK: - Get Weather by City Name
    func getWeather() {
        guard !city.trimmingCharacters(in: .whitespaces).isEmpty else {
            self.errorMessage = "Please enter a city name."
            return
        }

        isLoading = true
        errorMessage = nil
        weather = nil
        forecast = []

        service.fetchWeather(for: city) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let weatherData):
                    self.weather = weatherData
                    self.fetchForecast(lat: weatherData.coord.lat, lon: weatherData.coord.lon)
                case .failure(let error):
                    self.isLoading = false
                    self.errorMessage = "Could not fetch weather: \(error.localizedDescription)"
                }
            }
        }
    }

    // MARK: - Get Weather by Current Location
    func getWeatherByLocation() {
        errorMessage = nil
        isLoading = true
        locationManager.requestWhenInUseAuthorization()
        locationManager.requestLocation()
    }

    // MARK: - Fetch Forecast
    func fetchForecast(lat: Double, lon: Double) {
        service.fetchForecast(lat: lat, lon: lon) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success(let forecastData):
                    let daily = stride(from: 0, to: forecastData.list.count, by: 8).map {
                        forecastData.list[$0]
                    }
                    self.forecast = daily
                case .failure(let error):
                    self.errorMessage = "Could not fetch forecast: \(error.localizedDescription)"
                }
            }
        }
    }

    // MARK: - Weather Icon
    func weatherIconURL() -> URL? {
        guard let icon = weather?.weather.first?.icon else { return nil }
        return URL(string: "https://openweathermap.org/img/wn/\(icon)@2x.png")
    }
}

// MARK: - CLLocationManagerDelegate
extension WeatherViewModel: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.isLoading = false
            self.errorMessage = "Failed to get location: \(error.localizedDescription)"
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else {
            self.errorMessage = "No location data found."
            self.isLoading = false
            return
        }

        let lat = location.coordinate.latitude
        let lon = location.coordinate.longitude

        service.fetchWeatherByCoordinates(lat: lat, lon: lon) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let weatherData):
                    self.weather = weatherData
                    self.fetchForecast(lat: lat, lon: lon)
                case .failure(let error):
                    self.errorMessage = "Could not fetch weather: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
}

