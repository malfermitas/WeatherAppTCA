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
        let hour = Int(time.prefix(2)) ?? 0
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
        var periods: [PeriodWeather] = []
        var wind: String = "--"
        var humidity: String = "--"
        var rainChance: String = "--"
        var isUpdating: Bool = false
    }

    enum Action {
        case onAppear
        case hourlyWeatherResponse(Result<[HourlyWeatherModel], Error>)
        case hourlyItemTapped(HourlyWeather)
        case close
    }

    @Dependency(\.weatherClient) var weatherClient
    @Dependency(\.dismiss) var dismiss

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                state.isUpdating = true
                let city = state.city
                let dateString = state.day.day
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd"
                let date = formatter.date(from: dateString) ?? Date()
                
                return .run { send in
                    do {
                        let location = try await weatherClient.geocode(city)
                        let hourlyModels = try await weatherClient.fetchHourlyWeather(location.latitude, location.longitude, date)
                        await send(.hourlyWeatherResponse(.success(hourlyModels)))
                    } catch {
                        await send(.hourlyWeatherResponse(.failure(error)))
                    }
                }

            case let .hourlyWeatherResponse(.success(models)):
                state.isUpdating = false
                
                let selectedDayString = state.day.day
                let filteredModels = models.filter { $0.time.hasPrefix(selectedDayString) }
                let modelsToUse = filteredModels.isEmpty ? models : filteredModels
                
                let allHourly = modelsToUse.map { model in
                    return HourlyWeather(
                        time: model.time,
                        temp: Int(model.temperature2m),
                        icon: WeatherCodeMapper.icon(for: model.weatherCode ?? 0)
                    )
                }
                
                // Group by period
                var grouped: [WeatherPeriod: [HourlyWeather]] = [:]
                for hourly in allHourly {
                    let period = WeatherPeriod.from(time: hourly.time)
                    grouped[period, default: []].append(hourly)
                }
                
                state.periods = WeatherPeriod.allCases.compactMap { period in
                    guard let items = grouped[period], !items.isEmpty else { return nil }
                    return PeriodWeather(title: period.rawValue, items: items)
                }
                
                if let first = modelsToUse.first {
                    state.wind = "\(Int(first.windSpeed ?? 5)) m/s"
                    state.humidity = "\(Int(first.relativeHumidity2m ?? 60))%"
                    state.rainChance = "\(Int(first.rain * 100))%"
                }
                
                return .none

            case let .hourlyWeatherResponse(.failure(error)):
                state.isUpdating = false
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

extension HourlyWeatherModel {
    var windSpeed: Double? { 5.0 }
    var relativeHumidity2m: Double? { 60.0 }
}
