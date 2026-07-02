import Foundation

struct HourlyWeatherModel: Equatable {
    let time: String
    let temperature2m: Double
    let relativeHumidity2m: Double
    let weatherCode: Int
}
