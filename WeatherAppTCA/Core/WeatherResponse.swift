import Foundation

struct GeocodingResponse: Codable {
    let results: [Result]?

    struct Result: Codable {
        let latitude: Double
        let longitude: Double
        let name: String
    }
}

struct WeatherResponse: Codable {
    let latitude: Double
    let longitude: Double
    let current: Current
    let hourly: Hourly
    let daily: Daily

    struct Current: Codable {
        let time: String
        let temperature2m: Double
        let weatherCode: Int

        enum CodingKeys: String, CodingKey {
            case time
            case temperature2m = "temperature_2m"
            case weatherCode = "weather_code"
        }
    }

    struct Hourly: Codable, Sequence, IteratorProtocol {
        let time: [String]
        let temperature2m: [Double]
        let rain: [Double]
        let uvIndex: [Double]
        let visibility: [Double]
        let weatherCode: [Int]?

        enum CodingKeys: String, CodingKey {
            case time
            case temperature2m = "temperature_2m"
            case rain
            case uvIndex = "uv_index"
            case visibility
            case weatherCode = "weather_code"
        }

        private var index = 0

        mutating func next() -> HourlyWeatherModel? {
            guard index < time.count else { return nil }
            let model = HourlyWeatherModel(
                time: time[index],
                temperature2m: temperature2m[index],
                rain: rain[index],
                uvIndex: uvIndex[index],
                visibility: visibility[index],
                weatherCode: weatherCode?[index]
            )
            index += 1
            return model
        }
    }

    struct Daily: Codable, Sequence, IteratorProtocol {
        let time: [String]
        let sunrise: [String]
        let sunset: [String]
        let uvIndexMax: [Double]
        let weatherCode: [Int]
        let temperature2mMean: [Double]

        enum CodingKeys: String, CodingKey {
            case time
            case sunrise
            case sunset
            case uvIndexMax = "uv_index_max"
            case weatherCode = "weather_code"
            case temperature2mMean = "temperature_2m_mean"
        }

        private var index = 0

        mutating func next() -> DailyWeatherModel? {
            guard index < time.count else { return nil }
            let model = DailyWeatherModel(
                time: time[index],
                sunrise: sunrise[index],
                sunset: sunset[index],
                uvIndexMax: uvIndexMax[index],
                weatherCode: weatherCode[index],
                temperature2mMean: temperature2mMean[index]
            )
            index += 1
            return model
        }
    }
}
