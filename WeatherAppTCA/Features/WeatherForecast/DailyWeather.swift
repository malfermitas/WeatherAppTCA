import Foundation

struct DailyWeather: Identifiable, Equatable {
    let id = UUID()
    let day: String
    let weekday: String?
    let icon: String
    let condition: String
    let meanTemp: Int
    let sunrise: String
    let sunset: String
    let uvIndexMax: Double
    let windSpeedMax: Double
    let rainSum: Double

    init(model: DailyWeatherModel, weekday: String?) {
        self.day = model.time
        self.weekday = weekday ?? Self.weekday(from: model.time)
        self.icon = WeatherCodeMapper.icon(for: model.weatherCode)
        self.condition = WeatherCodeMapper.condition(for: model.weatherCode)
        self.meanTemp = Int(model.temperature2mMean)
        self.sunrise = Self.timeOnly(from: model.sunrise)
        self.sunset = Self.timeOnly(from: model.sunset)
        self.uvIndexMax = model.uvIndexMax
        self.windSpeedMax = model.windSpeed10mMax
        self.rainSum = model.rainSum
    }

    init(
        day: String,
        weekday: String,
        icon: String,
        condition: String,
        meanTemp: Int,
        sunrise: String = "--",
        sunset: String = "--",
        uvIndexMax: Double = 0,
        windSpeedMax: Double = 0,
        rainSum: Double = 0
    ) {
        self.day = day
        self.weekday = weekday
        self.icon = icon
        self.condition = condition
        self.meanTemp = meanTemp
        self.sunrise = sunrise
        self.sunset = sunset
        self.uvIndexMax = uvIndexMax
        self.windSpeedMax = windSpeedMax
        self.rainSum = rainSum
    }

    var formattedDate: String {
        guard let date = Self.dateParser.date(from: day) else { return day }
        return Self.displayFormatter.string(from: date)
    }

    private static func timeOnly(from value: String) -> String {
        if let t = value.split(separator: "T").last { return String(t) }
        return value
    }

    private static let dateParser: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private static let displayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter
    }()

    private static let weekdayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter
    }()

    private static func weekday(from dateString: String) -> String? {
        guard let date = dateParser.date(from: dateString) else { return nil }
        return weekdayFormatter.string(from: date)
    }
}
