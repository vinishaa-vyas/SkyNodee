import Foundation

// MARK: - Current Weather
struct WeatherResponse: Codable {
    let name: String
    let coord: Coord
    let weather: [Weather]
    let main: Main
    let wind: Wind
}

struct Coord: Codable {
    let lon: Double
    let lat: Double
}

struct Weather: Codable {
    let main: String
    let description: String
    let icon: String
}

struct Main: Codable {
    let temp: Double
    let humidity: Int
}

struct Wind: Codable {
    let speed: Double
}

// MARK: - 5-Day Forecast (3-hour intervals)
struct ForecastResponse: Codable {
    let list: [Forecast]
}

struct Forecast: Codable, Identifiable {
    let dt: TimeInterval
    let main: ForecastMain
    let weather: [Weather]

    var id: TimeInterval { dt }
}

struct ForecastMain: Codable {
    let temp: Double
}
