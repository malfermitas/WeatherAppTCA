import Foundation

struct DailyWeather: Identifiable, Equatable {
    let id = UUID()
    let day: String
    let icon: String
    let condition: String
    let meanTemp: Int

    init(model: DailyWeatherModel) {
        self.day = model.time
        self.icon = WeatherCodeMapper.icon(for: model.weatherCode)
        self.condition = WeatherCodeMapper.condition(for: model.weatherCode)
        self.meanTemp = Int(model.temperature2mMean)
    }

    init(day: String, icon: String, condition: String, meanTemp: Int) {
        self.day = day
        self.icon = icon
        self.condition = condition
        self.meanTemp = meanTemp
    }
}

