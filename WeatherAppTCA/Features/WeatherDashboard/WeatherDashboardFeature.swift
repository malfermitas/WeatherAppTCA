import ComposableArchitecture
import Foundation

@Reducer
struct WeatherDashboardFeature {
    @ObservableState
    struct State: Equatable {
        var city: String = "Minsk"
        var currentTemp: String = "--"
        var condition: String = "Loading..."
        var hourlyData: [HourlyWeather] = []
        var wind: String = "--"
        var humidity: String = "--"
        var rainChance: String = "--"
        var isUpdating: Bool = false
        @Presents var forecast: WeatherForecastFeature.State?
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
        case forecast(PresentationAction<WeatherForecastFeature.Action>)
    }

    @Dependency(\.weatherClient) var weatherClient
    @Dependency(\.locationClient) var locationClient

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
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
                }
                
                state.hourlyData = models.map { model in
                    HourlyWeather(model: model, weatherCode: models.first?.weatherCode ?? 0)
                }
                
                state.wind = "Updating..."
                state.humidity = "Updating..."
                state.rainChance = "Updating..."
                return .none

            case let .hourlyWeatherResponse(.failure(error)):
                state.isUpdating = false
                state.condition = "Error: \(error.localizedDescription)"
                return .none
                
            case let .dailyWeatherResponse(.success(models)):
                state.forecast = WeatherForecastFeature.State(city: state.city, dailyData: models.map { DailyWeather(model: $0) }, tomorrowHighlight: models.count > 1 ? DailyWeather(model: models[1]) : DailyWeather(model: models.first!))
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
                // If forecast data is already fetched, we can show it.
                // Assuming dailyWeatherResponse already populated it.
                return .none
                
            case .forecast:
                return .none
            }
        }
        .ifLet(\.$forecast, action: \.forecast) {
            WeatherForecastFeature()
        }
    }
}
