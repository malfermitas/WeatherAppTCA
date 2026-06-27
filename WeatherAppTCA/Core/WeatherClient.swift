import Foundation
import ComposableArchitecture

struct WeatherResponse: nonisolated Codable {
    let main: Main
    let weather: [Weather]
    
    struct Main: Codable {
        let temp: Double
    }
    
    struct Weather: Codable {
        let description: String
    }
}

@DependencyClient
struct WeatherClient {
    @DependencyEndpoint
    var fetchWeather: @Sendable (String) async throws -> String
}

extension WeatherClient: DependencyKey {
    static let liveValue = Self(
        fetchWeather: { city in
            let apiKey = "YOUR_OPENWEATHERMAP_API_KEY"
            let urlString = "https://api.openweathermap.org/data/2.5/weather?q=\(city)&appid=\(apiKey)&units=metric"
            
            guard let url = URL(string: urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "") else {
                throw URLError(.badURL)
            }
            
            let (data, _) = try await URLSession.shared.data(from: url)
            
            let decoder = JSONDecoder()
            let response = try decoder.decode(WeatherResponse.self, from: data)
            
            let temp = Int(response.main.temp)
            let desc = response.weather.first?.description.capitalized ?? "Unknown"
            
            return "\(desc), \(temp)°C"
        }
    )
    
}

extension DependencyValues {
    var weatherClient: WeatherClient {
        get { self[WeatherClient.self] }
        set { self[WeatherClient.self] = newValue }
    }
}
