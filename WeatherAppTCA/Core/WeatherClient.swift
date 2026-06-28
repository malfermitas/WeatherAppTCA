import Foundation
import ComposableArchitecture
import MapKit

struct Location: Codable, Equatable {
    let latitude: Double
    let longitude: Double
    let name: String
}

@DependencyClient
struct WeatherClient {
    @DependencyEndpoint
    var geocode: @Sendable (_ city: String) async throws -> Location
    @DependencyEndpoint
    var reverseGeocode: @Sendable (_ latitude: Double, _ longitude: Double) async throws -> String
    @DependencyEndpoint
    var fetchDailyWeather: @Sendable (_ latitude: Double, _ longitude: Double, _ date: Date) async throws -> [DailyWeatherModel]
    @DependencyEndpoint
    var fetchHourlyWeather: @Sendable (_ latitude: Double, _ longitude: Double, _ date: Date) async throws -> [HourlyWeatherModel]
}

extension WeatherClient: DependencyKey {
    static let liveValue = Self(
        geocode: { city in
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = city
            let search = MKLocalSearch(request: request)
            let response = try await search.start()
            guard let item = response.mapItems.first else {
                throw URLError(.fileDoesNotExist)
            }
            return Location(
                latitude: item.placemark.coordinate.latitude,
                longitude: item.placemark.coordinate.longitude,
                name: item.name ?? city
            )
        },
        reverseGeocode: { latitude, longitude in
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = "\(latitude), \(longitude)"
            let search = MKLocalSearch(request: request)
            let response = try await search.start()
            guard let item = response.mapItems.first else {
                throw URLError(.fileDoesNotExist)
            }
            return item.placemark.locality ?? item.placemark.name ?? "Current Location"
        },
        fetchDailyWeather: { latitude, longitude, _ in
            let forecastUrlString = "https://api.open-meteo.com/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&daily=sunrise,sunset,uv_index_max,weather_code,temperature_2m_mean&hourly=temperature_2m,rain,uv_index,visibility&current=temperature_2m,weather_code&timezone=auto&wind_speed_unit=ms&forecast_hours=12"
            guard let forecastUrl = URL(string: forecastUrlString) else {
                throw URLError(.badURL)
            }
            
            let (forecastData, _) = try await URLSession.shared.data(from: forecastUrl)
            let response = try JSONDecoder().decode(WeatherResponse.self, from: forecastData)
            return Array(response.daily)
        },
        fetchHourlyWeather: { latitude, longitude, _ in
            let forecastUrlString = "https://api.open-meteo.com/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&daily=sunrise,sunset,uv_index_max,weather_code,temperature_2m_mean&hourly=temperature_2m,rain,uv_index,visibility&current=temperature_2m,weather_code&timezone=auto&wind_speed_unit=ms&forecast_hours=12"
            guard let forecastUrl = URL(string: forecastUrlString) else {
                throw URLError(.badURL)
            }
            
            let (forecastData, _) = try await URLSession.shared.data(from: forecastUrl)
            let response = try JSONDecoder().decode(WeatherResponse.self, from: forecastData)
            return Array(response.hourly)
        }
    )
    
    static let mockValue = Self(
        geocode: { city in
            Location(latitude: 53.9006, longitude: 27.5590, name: city)
        },
        reverseGeocode: { _, _ in
            "Minsk"
        },
        fetchDailyWeather: { _, _, _ in
            [
                DailyWeatherModel(time: "2026-06-28", sunrise: "05:51", sunset: "23:11", uvIndexMax: 5.6, weatherCode: 0, temperature2mMean: 23.2),
                DailyWeatherModel(time: "2026-06-29", sunrise: "05:51", sunset: "23:11", uvIndexMax: 6.6, weatherCode: 1, temperature2mMean: 26.0),
                DailyWeatherModel(time: "2026-06-30", sunrise: "05:52", sunset: "23:10", uvIndexMax: 6.4, weatherCode: 61, temperature2mMean: 24.6),
                DailyWeatherModel(time: "2026-07-01", sunrise: "05:53", sunset: "23:10", uvIndexMax: 6.6, weatherCode: 95, temperature2mMean: 24.4),
                DailyWeatherModel(time: "2026-07-02", sunrise: "05:53", sunset: "23:10", uvIndexMax: 6.5, weatherCode: 3, temperature2mMean: 26.2),
                DailyWeatherModel(time: "2026-07-03", sunrise: "05:54", sunset: "23:09", uvIndexMax: 6.1, weatherCode: 3, temperature2mMean: 27.5),
                DailyWeatherModel(time: "2026-07-04", sunrise: "05:55", sunset: "23:09", uvIndexMax: 6.5, weatherCode: 3, temperature2mMean: 28.9)
            ]
        },
        fetchHourlyWeather: { _, _, _ in
            return [
                HourlyWeatherModel(time: "12:00", temperature2m: 23.5, rain: 0.0, uvIndex: 3.6, visibility: 41660, weatherCode: 0),
                HourlyWeatherModel(time: "13:00", temperature2m: 24.1, rain: 0.0, uvIndex: 4.3, visibility: 18720, weatherCode: 0),
                HourlyWeatherModel(time: "14:00", temperature2m: 25.1, rain: 0.0, uvIndex: 5.1, visibility: 46400, weatherCode: 1),
                HourlyWeatherModel(time: "15:00", temperature2m: 26.0, rain: 0.0, uvIndex: 5.6, visibility: 46380, weatherCode: 1),
                HourlyWeatherModel(time: "16:00", temperature2m: 26.4, rain: 0.0, uvIndex: 4.2, visibility: 19160, weatherCode: 1),
                HourlyWeatherModel(time: "17:00", temperature2m: 27.3, rain: 0.4, uvIndex: 4.1, visibility: 33160, weatherCode: 61),
                HourlyWeatherModel(time: "18:00", temperature2m: 27.7, rain: 0.0, uvIndex: 3.2, visibility: 7400, weatherCode: 61),
                HourlyWeatherModel(time: "19:00", temperature2m: 25.0, rain: 0.0, uvIndex: 4.7, visibility: 4540, weatherCode: 0),
                HourlyWeatherModel(time: "20:00", temperature2m: 24.7, rain: 0.0, uvIndex: 3.2, visibility: 5500, weatherCode: 0),
                HourlyWeatherModel(time: "21:00", temperature2m: 25.4, rain: 0.0, uvIndex: 2.4, visibility: 14260, weatherCode: 0),
                HourlyWeatherModel(time: "22:00", temperature2m: 25.1, rain: 0.0, uvIndex: 1.4, visibility: 38640, weatherCode: 0),
                HourlyWeatherModel(time: "23:00", temperature2m: 24.5, rain: 0.0, uvIndex: 0.6, visibility: 12620, weatherCode: 0)
            ]
        }
    )
    
    static var previewValue = Self.mockValue
}

extension DependencyValues {
    var weatherClient: WeatherClient {
        get { self[WeatherClient.self] }
        set { self[WeatherClient.self] = newValue }
    }
}
