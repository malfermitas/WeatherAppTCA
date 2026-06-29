import Foundation

struct DailyWeather: Identifiable, Equatable {
    let id = UUID()
    let day: String
    let weekday: String?
    let icon: String
    let condition: String
    let meanTemp: Int

    init(model: DailyWeatherModel, weekday: String?) {
        self.day = model.time
        self.weekday = weekday
        self.icon = WeatherCodeMapper.icon(for: model.weatherCode)
        self.condition = WeatherCodeMapper.condition(for: model.weatherCode)
        self.meanTemp = Int(model.temperature2mMean)
    }

    init(day: String, weekday: String, icon: String, condition: String, meanTemp: Int) {
        self.day = day
        self.weekday = weekday
        self.icon = icon
        self.condition = condition
        self.meanTemp = meanTemp
    }
}

