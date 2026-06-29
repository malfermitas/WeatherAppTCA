import ComposableArchitecture
import Foundation

@Reducer
struct WeatherDashboardFeature {
    @ObservableState
    struct State {
        var city: String = "Minsk"
        var shouldUseCurrentLocation: Bool = true
        var currentTemp: String = "--"
        var condition: String = "Loading..."
        var hourlyData: [HourlyWeather] = []
        var wind: String = "--"
        var humidity: String = "--"
        var rainChance: String = "--"
        var isUpdating: Bool = false
        var dailyWeatherForecast: [DailyWeather] = []
        var path = StackState<Path.State>()
    }

    enum Action {
        case onAppear
        case locationFetched(latitude: Double, longitude: Double)
        case reverseGeocodeResponse(Result<String, Error>)
        case hourlyWeatherResponse(Result<[HourlyWeatherModel], Error>)
        case dailyWeatherResponse(Result<[DailyWeatherModel], Error>) // Need daily data for forecast
        case fallbackToDefaultCity
        case geocodeResponse(Result<Location, Error>)
        case hourlyItemTapped(HourlyWeather)
        case openForecast
        case path(StackAction<Path.State, Path.Action>)
    }

    @Dependency(\.weatherClient) var weatherClient
    @Dependency(\.locationClient) var locationClient
    
    private let weekdayFormatter = DateFormatter()
    
    @Reducer
    enum Path {
        case forecast(WeatherForecastFeature)
    }

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                if !state.shouldUseCurrentLocation {
                    return .send(.fallbackToDefaultCity)
                }
                state.isUpdating = true
                return .run { send in
                    do {
                        let (lat, lon) = try await locationClient.requestLocation()
                        await send(.locationFetched(latitude: lat, longitude: lon))
                    } catch {
                        await send(.fallbackToDefaultCity)
                    }
                }

            case let .locationFetched(lat, lon):
                return .run { send in
                    do {
                        let cityName = try await weatherClient.reverseGeocode(lat, lon)
                        await send(.reverseGeocodeResponse(.success(cityName)))
                    } catch {
                        await send(.reverseGeocodeResponse(.failure(error)))
                    }
                    
                    do {
                        let hourlyModels = try await weatherClient.fetchHourlyWeather(lat, lon, Date())
                        await send(.hourlyWeatherResponse(.success(hourlyModels)))
                    } catch {
                        await send(.hourlyWeatherResponse(.failure(error)))
                    }

                    do {
                        let dailyModels = try await weatherClient.fetchDailyWeather(lat, lon, Date())
                        await send(.dailyWeatherResponse(.success(dailyModels)))
                    } catch {
                        await send(.dailyWeatherResponse(.failure(error)))
                    }
                }

            case let .reverseGeocodeResponse(.success(cityName)):
                state.city = cityName
                return .none

            case .reverseGeocodeResponse(.failure):
                state.city = "Current Location"
                return .none

            case .fallbackToDefaultCity:
                let defaultCity = state.city
                return .run { send in
                    do {
                        let location = try await weatherClient.geocode(defaultCity)
                        await send(.geocodeResponse(.success(location)))
                    } catch {
                        await send(.geocodeResponse(.failure(error)))
                    }
                }

            case let .geocodeResponse(.success(location)):
                state.city = location.name
                return .run { send in
                    do {
                        let hourlyModels = try await weatherClient.fetchHourlyWeather(location.latitude, location.longitude, Date())
                        await send(.hourlyWeatherResponse(.success(hourlyModels)))
                    } catch {
                        await send(.hourlyWeatherResponse(.failure(error)))
                    }
                    do {
                        let dailyModels = try await weatherClient.fetchDailyWeather(location.latitude, location.longitude, Date())
                        await send(.dailyWeatherResponse(.success(dailyModels)))
                    } catch {
                        await send(.dailyWeatherResponse(.failure(error)))
                    }
                }

            case let .geocodeResponse(.failure(error)):
                state.isUpdating = false
                state.condition = "Error: \(error.localizedDescription)"
                return .none

            case let .hourlyWeatherResponse(.success(models)):
                state.isUpdating = false
                if let first = models.first {
                    state.currentTemp = "\(Int(first.temperature2m))°"
                    state.condition = WeatherCodeMapper.condition(for: first.weatherCode ?? 0)
                    state.wind = String(first.windSpeed ?? 0)
                    state.humidity = "\(first.relativeHumidity2m ?? 0)%"
                    state.rainChance = "\(first.rain)%"
                }
                
                state.hourlyData = models.map { model in
                    HourlyWeather(model: model, weatherCode: models.first?.weatherCode ?? 0)
                }
                return .none

            case let .hourlyWeatherResponse(.failure(error)):
                state.isUpdating = false
                state.condition = "Error: \(error.localizedDescription)"
                return .none
                
            case let .dailyWeatherResponse(.success(models)):
                state.dailyWeatherForecast = models.map { model in
                    let weekday = weekday(from: model.time)
                    let shortDate = shortDate(from: model.time)
                    return DailyWeather(
                        day: shortDate,
                        weekday: weekday,
                        icon: WeatherCodeMapper.icon(for: model.weatherCode),
                        condition: WeatherCodeMapper.condition(for: model.weatherCode),
                        meanTemp: Int(model.temperature2mMean)
                    )
                }
                return .none

            case .dailyWeatherResponse(.failure):
                return .none

            case let .hourlyItemTapped(item):
                state.hourlyData = state.hourlyData.map { 
                    var updated = $0
                    updated.isSelected = ($0.id == item.id)
                    return updated
                }
                return .none
                
            case .openForecast:
                state.path.append(
                    .forecast(
                        WeatherForecastFeature.State(
                            city: state.city,
                            dailyData: state.dailyWeatherForecast,
                            tomorrowHighlight: state.dailyWeatherForecast.count > 1 ? state.dailyWeatherForecast[1] : state.dailyWeatherForecast.first
                        )
                    )
                )
                return .none
                
            case .path:
                return .none
            }
        }
        .forEach(\.path, action: \.path)
    }

    private func weekday(from dateString: String) -> String {
        weekdayFormatter.dateFormat = "yyyy-MM-dd"
        guard let date = weekdayFormatter.date(from: dateString) else { return dateString }
        weekdayFormatter.dateFormat = "EEEE"
        return weekdayFormatter.string(from: date)
    }

    private func shortDate(from dateString: String) -> String {
        weekdayFormatter.dateFormat = "yyyy-MM-dd"
        guard let date = weekdayFormatter.date(from: dateString) else { return dateString }
        weekdayFormatter.dateFormat = "MMM d"
        return weekdayFormatter.string(from: date)
    }
}
