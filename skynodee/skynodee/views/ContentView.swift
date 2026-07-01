import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = WeatherViewModel()

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: gradientForWeather(viewModel.weather?.weather.first?.main),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {

                        // City input field
                        TextField("Enter city", text: $viewModel.city)
                            .padding()
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(10)
                            .padding(.horizontal)

                        // Buttons
                        HStack(spacing: 12) {
                            Button(action: {
                                viewModel.getWeather()
                            }) {
                                Text("Get Weather")
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(Color.white.opacity(0.9))
                                    .foregroundColor(.blue)
                                    .cornerRadius(10)
                            }

                            Button(action: {
                                viewModel.getWeatherByLocation()
                            }) {
                                Label("Use My Location", systemImage: "location.fill")
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(Color.white.opacity(0.9))
                                    .foregroundColor(.green)
                                    .cornerRadius(10)
                            }
                        }

                        // Loading indicator
                        if viewModel.isLoading {
                            ProgressView("Loading...")
                                .padding()
                                .foregroundColor(.white)
                        }

                        // Error message
                        if let error = viewModel.errorMessage {
                            Text(error)
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }

                        // Current Weather View
                        if let weather = viewModel.weather {
                            VStack(spacing: 10) {
                                Text("📍 \(weather.name)")
                                    .font(.title3)
                                    .foregroundColor(.white)

                                AsyncImage(url: viewModel.weatherIconURL()) { image in
                                    image
                                        .resizable()
                                        .frame(width: 80, height: 80)
                                } placeholder: {
                                    ProgressView()
                                }

                                Text("\(Int(weather.main.temp))°C")
                                    .font(.system(size: 48, weight: .bold))
                                    .foregroundColor(.white)

                                Text(weather.weather.first?.description.capitalized ?? "")
                                    .font(.subheadline)
                                    .foregroundColor(.white)

                                HStack(spacing: 40) {
                                    VStack {
                                        Text("💧 Humidity")
                                            .font(.caption)
                                        Text("\(weather.main.humidity)%")
                                            .font(.caption2)
                                    }

                                    VStack {
                                        Text("💨 Wind")
                                            .font(.caption)
                                        Text("\(weather.wind.speed, specifier: "%.1f") m/s")
                                            .font(.caption2)
                                    }
                                }
                                .foregroundColor(.white)
                            }
                            .padding()
                            .background(Color.black.opacity(0.25))
                            .cornerRadius(16)
                            .padding(.horizontal)
                        }

                        // 5-Day Forecast
                        if !viewModel.forecast.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("5-Day Forecast")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding(.leading)

                                ForEach(viewModel.forecast.prefix(5)) { forecast in
                                    HStack {
                                        Text(dayName(from: forecast.dt))
                                            .foregroundColor(.white)
                                            .font(.subheadline)
                                            .frame(width: 100, alignment: .leading)

                                        AsyncImage(url: iconURL(for: forecast.weather.first?.icon)) { image in
                                            image
                                                .resizable()
                                                .frame(width: 30, height: 30)
                                        } placeholder: {
                                            ProgressView()
                                        }

                                        Spacer()

                                        Text("\(Int(forecast.main.temp))°C")
                                            .foregroundColor(.white)
                                            .font(.subheadline)
                                    }
                                    .padding()
                                    .background(Color.white.opacity(0.15))
                                    .cornerRadius(12)
                                    .padding(.horizontal)
                                }
                            }
                        }

                        Spacer()
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("Skynode 🌍")
        }
    }

    // MARK: - Helpers

    func gradientForWeather(_ condition: String?) -> Gradient {
        switch condition?.lowercased() {
        case "clear": return Gradient(colors: [Color.blue, Color.cyan])
        case "clouds": return Gradient(colors: [Color.gray, Color.blue.opacity(0.4)])
        case "rain", "drizzle": return Gradient(colors: [Color.indigo, Color.blue])
        case "thunderstorm": return Gradient(colors: [Color.purple, Color.gray])
        case "snow": return Gradient(colors: [Color.white, Color.gray.opacity(0.5)])
        case "mist", "fog": return Gradient(colors: [Color.gray.opacity(0.7), Color.gray.opacity(0.3)])
        default: return Gradient(colors: [Color.teal, Color.blue])
        }
    }

    func dayName(from timestamp: TimeInterval) -> String {
        let date = Date(timeIntervalSince1970: timestamp)
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }

    func iconURL(for icon: String?) -> URL? {
        guard let icon = icon else { return nil }
        return URL(string: "https://openweathermap.org/img/wn/\(icon)@2x.png")
    }
}

#Preview {
    ContentView()
}

