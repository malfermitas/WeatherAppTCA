import Foundation

struct GeocodingResponse: Codable {
    let results: [Result]?

    struct Result: Codable {
        let latitude: Double
        let longitude: Double
        let name: String
    }
}

struct WeatherSnapshot: Equatable {
    let current: CurrentWeather
    let hourly: [HourlyWeatherModel]
    let daily: [DailyWeatherModel]
}

struct CurrentWeather: Equatable {
    let temperature: Double
    let weatherCode: Int
    let precipitation: Double
    let rain: Double
    let humidity: Double
}

struct WeatherResponse: Decodable {
    let current: Current
    let hourly: Hourly
    let daily: Daily

    struct Current: Decodable {
        let temperature2m: Double
        let weatherCode: Int
        let precipitation: Double
        let rain: Double
        let relativeHumidity2m: Double

        enum CodingKeys: String, CodingKey {
            case temperature2m = "temperature_2m"
            case weatherCode = "weather_code"
            case precipitation
            case rain
            case relativeHumidity2m = "relative_humidity_2m"
        }

        var model: CurrentWeather {
            CurrentWeather(
                temperature: temperature2m,
                weatherCode: weatherCode,
                precipitation: precipitation,
                rain: rain,
                humidity: relativeHumidity2m
            )
        }
    }

    struct Hourly: Decodable {
        let time: [String]
        let temperature2m: [Double]
        let relativeHumidity2m: [Double]
        let weatherCode: [Int]

        enum CodingKeys: String, CodingKey {
            case time
            case temperature2m = "temperature_2m"
            case relativeHumidity2m = "relative_humidity_2m"
            case weatherCode = "weather_code"
        }

        var models: [HourlyWeatherModel] {
            guard let count = [time.count, temperature2m.count, relativeHumidity2m.count, weatherCode.count].max(),
                  count > 0 else { return [] }
            return (0..<count).map { index in
                HourlyWeatherModel(
                    time: time[index],
                    temperature2m: temperature2m[index],
                    relativeHumidity2m: relativeHumidity2m[index],
                    weatherCode: weatherCode[index]
                )
            }
        }
    }

    struct Daily: Decodable {
        let time: [String]
        let sunrise: [String]
        let sunset: [String]
        let uvIndexMax: [Double]
        let weatherCode: [Int]
        let temperature2mMean: [Double]
        let temperature2mMax: [Double]
        let temperature2mMin: [Double]
        let rainSum: [Double]
        let windSpeed10mMax: [Double]

        enum CodingKeys: String, CodingKey {
            case time
            case sunrise
            case sunset
            case uvIndexMax = "uv_index_max"
            case weatherCode = "weather_code"
            case temperature2mMean = "temperature_2m_mean"
            case temperature2mMax = "temperature_2m_max"
            case temperature2mMin = "temperature_2m_min"
            case rainSum = "rain_sum"
            case windSpeed10mMax = "wind_speed_10m_max"
        }

        var models: [DailyWeatherModel] {
            let counts = [time.count, sunrise.count, sunset.count, uvIndexMax.count, weatherCode.count,
                          temperature2mMean.count, temperature2mMax.count, temperature2mMin.count,
                          rainSum.count, windSpeed10mMax.count]
            guard let count = counts.max(), count > 0 else { return [] }
            return (0..<count).map { index in
                DailyWeatherModel(
                    time: time[index],
                    sunrise: sunrise[index],
                    sunset: sunset[index],
                    uvIndexMax: uvIndexMax[index],
                    weatherCode: weatherCode[index],
                    temperature2mMean: temperature2mMean[index],
                    temperature2mMax: temperature2mMax[index],
                    temperature2mMin: temperature2mMin[index],
                    rainSum: rainSum[index],
                    windSpeed10mMax: windSpeed10mMax[index]
                )
            }
        }
    }

    var snapshot: WeatherSnapshot {
        WeatherSnapshot(
            current: current.model,
            hourly: hourly.models,
            daily: daily.models
        )
    }
}
