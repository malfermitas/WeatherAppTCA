import Foundation

struct HourlyWeather: Identifiable, Equatable {
    let id = UUID()
    let time: String
    let temp: Int
    let icon: String
    var isSelected: Bool = false

    init(model: HourlyWeatherModel, weatherCode: Int) {
        self.time = model.time
        self.temp = Int(model.temperature2m)
        self.icon = WeatherCodeMapper.icon(for: model.weatherCode ?? weatherCode)
    }

    init(time: String, temp: Int, icon: String, isSelected: Bool = false) {
        self.time = time
        self.temp = temp
        self.icon = icon
        self.isSelected = isSelected
    }
}
