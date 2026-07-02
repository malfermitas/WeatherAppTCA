import ComposableArchitecture
import Foundation

struct PeriodWeather: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let items: [HourlyWeather]
}

enum WeatherPeriod: String, CaseIterable {
    case morning = "Morning"
    case day = "Day"
    case evening = "Evening"
    case night = "Night"

    static func from(time: String) -> WeatherPeriod {
        let hourSegment: String
        if let t = time.split(separator: "T").last {
            hourSegment = String(t.prefix(2))
        } else {
            hourSegment = String(time.prefix(2))
        }
        let hour = Int(hourSegment) ?? 0
        switch hour {
        case 6..<12: return .morning
        case 12..<18: return .day
        case 18..<21: return .evening
        default: return .night
        }
    }
}

@Reducer
struct SelectedDayWeatherFeature {
    @ObservableState
    struct State: Equatable {
        var city: String
        var day: DailyWeather
        var hourly: [HourlyWeatherModel] = []
        var periods: [PeriodWeather] = []
        var wind: String = "--"
        var humidity: String = "--"
        var rainChance: String = "--"

        init(city: String, day: DailyWeather, hourly: [HourlyWeatherModel] = []) {
            self.city = city
            self.day = day
            self.hourly = hourly
        }
    }

    enum Action {
        case onAppear
        case hourlyItemTapped(HourlyWeather)
        case close
    }

    @Dependency(\.dismiss) var dismiss

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                let selectedDayString = state.day.day
                let dayHourly = state.hourly.filter { $0.time.hasPrefix(selectedDayString) }
                let modelsToUse = dayHourly.isEmpty ? Array(state.hourly.prefix(24)) : dayHourly

                let allHourly = modelsToUse.map { model in
                    HourlyWeather(
                        time: model.time,
                        temp: Int(model.temperature2m),
                        icon: WeatherCodeMapper.icon(for: model.weatherCode)
                    )
                }

                var grouped: [WeatherPeriod: [HourlyWeather]] = [:]
                for hourly in allHourly {
                    let period = WeatherPeriod.from(time: hourly.time)
                    grouped[period, default: []].append(hourly)
                }

                state.periods = WeatherPeriod.allCases.compactMap { period in
                    guard let items = grouped[period], !items.isEmpty else { return nil }
                    return PeriodWeather(title: period.rawValue, items: items)
                }

                state.wind = "\(Int(state.day.windSpeedMax)) m/s"
                state.rainChance = String(format: "%.1f mm", state.day.rainSum)
                if modelsToUse.isEmpty {
                    state.humidity = "--"
                } else {
                    let total = modelsToUse.reduce(0.0) { $0 + $1.relativeHumidity2m }
                    state.humidity = "\(Int(total / Double(modelsToUse.count)))%"
                }
                return .none

            case let .hourlyItemTapped(item):
                state.periods = state.periods.map { period in
                    PeriodWeather(title: period.title, items: period.items.map {
                        var updated = $0
                        updated.isSelected = ($0.id == item.id)
                        return updated
                    })
                }
                return .none

            case .close:
                return .run { _ in await dismiss() }
            }
        }
    }
}
