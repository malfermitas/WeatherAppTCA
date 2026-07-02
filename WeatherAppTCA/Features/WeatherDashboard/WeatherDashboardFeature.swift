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
        var hourlyModels: [HourlyWeatherModel] = []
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
        case weatherResponse(Result<WeatherSnapshot, Error>)
        case fallbackToDefaultCity
        case geocodeResponse(Result<Location, Error>)
        case hourlyItemTapped(HourlyWeather)
        case openForecast
        case path(StackAction<Path.State, Path.Action>)
    }

    @Dependency(\.weatherClient) var weatherClient
    @Dependency(\.locationClient) var locationClient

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
                        let snapshot = try await weatherClient.fetchWeather(lat, lon)
                        await send(.weatherResponse(.success(snapshot)))
                    } catch {
                        await send(.weatherResponse(.failure(error)))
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
                        let snapshot = try await weatherClient.fetchWeather(location.latitude, location.longitude)
                        await send(.weatherResponse(.success(snapshot)))
                    } catch {
                        await send(.weatherResponse(.failure(error)))
                    }
                }

            case let .geocodeResponse(.failure(error)):
                state.isUpdating = false
                state.condition = "Error: \(error.localizedDescription)"
                return .none

            case let .weatherResponse(.success(snapshot)):
                state.isUpdating = false
                state.condition = WeatherCodeMapper.condition(for: snapshot.current.weatherCode)
                state.currentTemp = "\(Int(snapshot.current.temperature))°"
                state.humidity = "\(Int(snapshot.current.humidity))%"
                state.rainChance = String(format: "%.1f mm", snapshot.current.precipitation)
                state.wind = "\(Int(snapshot.daily.first?.windSpeed10mMax ?? 0)) m/s"

                state.hourlyModels = snapshot.hourly
                state.hourlyData = Self.upcomingHours(snapshot.hourly).map { HourlyWeather(model: $0) }

                state.dailyWeatherForecast = snapshot.daily.map { model in
                    DailyWeather(model: model, weekday: nil)
                }
                return .none

            case let .weatherResponse(.failure(error)):
                state.isUpdating = false
                state.condition = "Error: \(error.localizedDescription)"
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
                            tomorrowHighlight: state.dailyWeatherForecast.count > 1 ? state.dailyWeatherForecast[1] : state.dailyWeatherForecast.first,
                            hourly: state.hourlyModels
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

    private static func upcomingHours(_ models: [HourlyWeatherModel], limit: Int = 24) -> [HourlyWeatherModel] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm"
        let now = Date()
        return models
            .compactMap { model -> (Date, HourlyWeatherModel)? in
                guard let date = formatter.date(from: model.time) else { return nil }
                return (date, model)
            }
            .filter { $0.0 >= now }
            .sorted { $0.0 < $1.0 }
            .prefix(limit)
            .map { $0.1 }
    }
}
