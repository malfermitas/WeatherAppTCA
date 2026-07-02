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
    var fetchWeather: @Sendable (_ latitude: Double, _ longitude: Double) async throws -> WeatherSnapshot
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
        fetchWeather: { latitude, longitude in
            let daily = "sunrise,sunset,uv_index_max,weather_code,temperature_2m_mean,temperature_2m_max,temperature_2m_min,uv_index_clear_sky_max,rain_sum,wind_speed_10m_max,wind_gusts_10m_max"
            let hourly = "temperature_2m,relative_humidity_2m,weather_code"
            let current = "temperature_2m,weather_code,precipitation,rain,relative_humidity_2m"
            let forecastUrlString = "https://api.open-meteo.com/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&daily=\(daily)&hourly=\(hourly)&current=\(current)&timezone=auto&wind_speed_unit=ms"
            guard let forecastUrl = URL(string: forecastUrlString) else {
                throw URLError(.badURL)
            }

            let (forecastData, _) = try await URLSession.shared.data(from: forecastUrl)
            let response = try JSONDecoder().decode(WeatherResponse.self, from: forecastData)
            return response.snapshot
        }
    )

    static let mockValue = Self(
        geocode: { city in
            Location(latitude: 53.9006, longitude: 27.5590, name: city)
        },
        reverseGeocode: { _, _ in
            "Minsk"
        },
        fetchWeather: { _, _ in
            Self.makeMockSnapshot()
        }
    )

    static var previewValue = Self.mockValue

    static func makeMockSnapshot() -> WeatherSnapshot {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)

        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "yyyy-MM-dd"
        let hourFormatter = DateFormatter()
        hourFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm"

        let dailyCodes = [0, 1, 61, 3, 95, 45, 2]
        let daily: [DailyWeatherModel] = (0..<7).map { d in
            let day = calendar.date(byAdding: .day, value: d, to: startOfDay)!
            return DailyWeatherModel(
                time: dayFormatter.string(from: day),
                sunrise: "05:5\(d % 10)",
                sunset: "21:0\(d % 10)",
                uvIndexMax: 4.0 + Double(d),
                weatherCode: dailyCodes[d % dailyCodes.count],
                temperature2mMean: 20.0 + Double(d),
                temperature2mMax: 25.0 + Double(d),
                temperature2mMin: 15.0 + Double(d),
                rainSum: Double(d % 3) * 0.5,
                windSpeed10mMax: 3.0 + Double(d)
            )
        }

        let hourlyCodes = [0, 1, 2, 3, 61, 0]
        let hourly: [HourlyWeatherModel] = (0..<168).map { h in
            let date = calendar.date(byAdding: .hour, value: h, to: startOfDay)!
            return HourlyWeatherModel(
                time: hourFormatter.string(from: date),
                temperature2m: 15.0 + 10.0 * sin(Double(h) / 24.0 * .pi),
                relativeHumidity2m: 50.0 + Double(h % 30),
                weatherCode: hourlyCodes[h % hourlyCodes.count]
            )
        }

        return WeatherSnapshot(
            current: CurrentWeather(temperature: 22.0, weatherCode: 0, precipitation: 0.0, rain: 0.0, humidity: 55.0),
            hourly: hourly,
            daily: daily
        )
    }
}

extension DependencyValues {
    var weatherClient: WeatherClient {
        get { self[WeatherClient.self] }
        set { self[WeatherClient.self] = newValue }
    }
}
