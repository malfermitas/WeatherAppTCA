import Foundation

struct DailyWeatherModel: Equatable {
    let time: String
    let sunrise: String
    let sunset: String
    let uvIndexMax: Double
    let weatherCode: Int
    let temperature2mMean: Double
    let temperature2mMax: Double
    let temperature2mMin: Double
    let rainSum: Double
    let windSpeed10mMax: Double
}
