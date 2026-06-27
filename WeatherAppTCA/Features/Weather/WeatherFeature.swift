import ComposableArchitecture
import Foundation

@Reducer
struct WeatherFeature {
    @ObservableState
    struct State: Equatable {
        var city: String = ""
        var weather: String = ""
        var isLoading: Bool = false
    }

    enum Action {
        case cityChanged(String)
        case fetchWeather
        case weatherResponse(Result<String, Error>)
    }

    @Dependency(\.weatherClient) var weatherClient

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
                case let .cityChanged(city):
                    state.city = city
                    return .none

                case .fetchWeather:
                    state.isLoading = true
                    let city = state.city
                    return .run { send in
                        do {
                            let weather = try await weatherClient.fetchWeather(city)
                            await send(.weatherResponse(.success(weather)))
                        } catch {
                            await send(.weatherResponse(.failure(error)))
                        }
                    }

                case let .weatherResponse(.success(weather)):
                    state.isLoading = false
                    state.weather = weather
                    return .none

                case let .weatherResponse(.failure(error)):
                    state.isLoading = false
                    state.weather = "Error: \(error.localizedDescription)"
                    return .none
            }
        }
    }
}
