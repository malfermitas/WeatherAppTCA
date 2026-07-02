import Foundation

struct HourlyWeather: Identifiable, Equatable {
    let id = UUID()
    let time: String
    let temp: Int
    let icon: String
    var isSelected: Bool = false

    init(model: HourlyWeatherModel) {
        self.time = model.time
        self.temp = Int(model.temperature2m)
        self.icon = WeatherCodeMapper.icon(for: model.weatherCode)
    }

    init(time: String, temp: Int, icon: String, isSelected: Bool = false) {
        self.time = time
        self.temp = temp
        self.icon = icon
        self.isSelected = isSelected
    }

    var displayTime: String {
        if let t = time.split(separator: "T").last { return String(t) }
        return time
    }
}
