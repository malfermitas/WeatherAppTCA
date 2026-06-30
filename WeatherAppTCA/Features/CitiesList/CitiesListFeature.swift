import ComposableArchitecture
import Foundation
import SwiftUI

@Reducer
struct CitiesListFeature {
    @ObservableState
    struct State {
        var cities: [String] = ["Minsk"]
        var cityWeather: [String: CityWeatherInfo] = [:]
        var isSearchPresented: Bool = false
        var searchText: String = ""
        var searchResults: [SearchResult] = []
        var isSearchLoading: Bool = false
        var path = StackState<Path.State>()
    }

    struct CityWeatherInfo: Equatable {
        var temperature: String = "--"
        var condition: String = "Loading..."
        var icon: String = "cloud.fill"
        var weatherCode: Int = 0
    }

    struct SearchResult: Identifiable, Equatable {
        let id = UUID()
        let name: String
        let latitude: Double
        let longitude: Double
        var weather: CityWeatherInfo?
    }

    enum Action {
        case onAppear
        case addCity(String)
        case removeCity(atOffsets: IndexSet)
        case cityTapped(String)
        case cityWeatherLoaded(String, Result<(temperature: Double, weatherCode: Int), Error>)
        case presentSearch
        case dismissSearch
        case searchTextChanged(String)
        case searchResultsLoaded(Result<[SearchResult], Error>)
        case addCityFromSearch(SearchResult)
        case path(StackAction<Path.State, Path.Action>)
    }

    @Reducer
    enum Path {
        case dashboard(WeatherDashboardFeature)
    }

    @Dependency(\.weatherClient) var weatherClient
    @Dependency(\.continuousClock) var clock

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                let cities = state.cities
                return .run { send in
                    for city in cities {
                        await fetchWeather(for: city, send: send)
                    }
                }

            case let .addCity(city):
                guard !state.cities.contains(city) else { return .none }
                state.cities.append(city)
                return .run { send in
                    await fetchWeather(for: city, send: send)
                }

            case let .removeCity(offsets):
                state.cities.remove(atOffsets: offsets)
                return .none

            case let .cityTapped(city):
                state.path.append(
                    .dashboard(
                        WeatherDashboardFeature.State(
                            city: city,
                            shouldUseCurrentLocation: false
                        )
                    )
                )
                return .none

            case let .cityWeatherLoaded(city, .success(weather)):
                state.cityWeather[city] = CityWeatherInfo(
                    temperature: "\(Int(weather.temperature))°",
                    condition: WeatherCodeMapper.condition(for: weather.weatherCode),
                    icon: WeatherCodeMapper.icon(for: weather.weatherCode),
                    weatherCode: weather.weatherCode
                )
                return .none

            case let .cityWeatherLoaded(city, .failure):
                state.cityWeather[city] = CityWeatherInfo(
                    temperature: "--",
                    condition: "Unavailable",
                    icon: "exclamationmark.triangle.fill",
                    weatherCode: 0
                )
                return .none

            case .presentSearch:
                state.isSearchPresented = true
                state.searchText = ""
                state.searchResults = []
                state.isSearchLoading = false
                return .none

            case .dismissSearch:
                state.isSearchPresented = false
                state.searchText = ""
                state.searchResults = []
                state.isSearchLoading = false
                return .cancel(id: SearchID())

            case let .searchTextChanged(text):
                state.searchText = text
                guard !text.trimmingCharacters(in: .whitespaces).isEmpty else {
                    state.searchResults = []
                    state.isSearchLoading = false
                    return .cancel(id: SearchID())
                }
                state.isSearchLoading = true
                return .run { send in
                    try await self.clock.sleep(for: .milliseconds(400))
                    do {
                        let location = try await self.weatherClient.geocode(text)
                        let hourlyModels = try await self.weatherClient.fetchHourlyWeather(
                            location.latitude, location.longitude, Date()
                        )
                        let weatherInfo: CityWeatherInfo
                        if let first = hourlyModels.first {
                            weatherInfo = CityWeatherInfo(
                                temperature: "\(Int(first.temperature2m))°",
                                condition: WeatherCodeMapper.condition(for: first.weatherCode ?? 0),
                                icon: WeatherCodeMapper.icon(for: first.weatherCode ?? 0),
                                weatherCode: first.weatherCode ?? 0
                            )
                        } else {
                            weatherInfo = CityWeatherInfo()
                        }
                        let result = SearchResult(
                            name: location.name,
                            latitude: location.latitude,
                            longitude: location.longitude,
                            weather: weatherInfo
                        )
                        await send(.searchResultsLoaded(.success([result])))
                    } catch {
                        await send(.searchResultsLoaded(.failure(error)))
                    }
                }
                .cancellable(id: SearchID(), cancelInFlight: true)

            case let .searchResultsLoaded(.success(results)):
                state.searchResults = results
                state.isSearchLoading = false
                return .none

            case .searchResultsLoaded(.failure):
                state.searchResults = []
                state.isSearchLoading = false
                return .none

            case let .addCityFromSearch(result):
                let cityName = result.name
                let weatherInfo = result.weather
                state.isSearchPresented = false
                state.searchText = ""
                state.searchResults = []
                state.isSearchLoading = false
                guard !state.cities.contains(cityName) else { return .none }
                state.cities.append(cityName)
                if let weather = weatherInfo {
                    state.cityWeather[cityName] = weather
                }
                return .none

            case .path:
                return .none
            }
        }
        .forEach(\.path, action: \.path)
    }

    private func fetchWeather(for city: String, send: Send<Action>) async {
        do {
            let location = try await weatherClient.geocode(city)
            let hourlyModels = try await weatherClient.fetchHourlyWeather(
                location.latitude, location.longitude, Date()
            )
            if let first = hourlyModels.first {
                await send(.cityWeatherLoaded(city, .success((
                    temperature: first.temperature2m,
                    weatherCode: first.weatherCode ?? 0
                ))))
            }
        } catch {
            await send(.cityWeatherLoaded(city, .failure(error)))
        }
    }

    private struct SearchID: nonisolated Hashable {}
}
