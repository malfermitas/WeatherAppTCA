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
        var isAddingCurrentLocation: Bool = false
        var locationError: String?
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
        case refresh
        case addCity(String)
        case removeCity(atOffsets: IndexSet)
        case cityTapped(String)
        case retryWeather(String)
        case cityWeatherLoaded(String, Result<(temperature: Double, weatherCode: Int), Error>)
        case presentSearch
        case dismissSearch
        case searchTextChanged(String)
        case searchResultsLoaded(Result<[SearchResult], Error>)
        case addCityFromSearch(SearchResult)
        case addCityByCurrentLocation
        case currentLocationCityLoaded(Result<(name: String, temperature: Double, weatherCode: Int), Error>)
        case dismissLocationError
        case path(StackAction<Path.State, Path.Action>)
    }

    @Reducer
    enum Path {
        case dashboard(WeatherDashboardFeature)
    }

    @Dependency(\.weatherClient) var weatherClient
    @Dependency(\.locationClient) var locationClient
    @Dependency(\.continuousClock) var clock

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                let cities = state.cities
                return .run { send in
                    for city in cities {
                        await loadWeather(for: city, send: send)
                    }
                }

            case .refresh:
                let cities = state.cities
                return .run { send in
                    for city in cities {
                        await loadWeather(for: city, send: send)
                    }
                }

            case let .addCity(city):
                guard !state.cities.contains(city) else { return .none }
                state.cities.append(city)
                return .run { send in
                    await loadWeather(for: city, send: send)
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

            case let .retryWeather(city):
                guard state.cities.contains(city) else { return .none }
                state.cityWeather[city] = nil
                return .run { send in
                    await loadWeather(for: city, send: send)
                }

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

            case .addCityByCurrentLocation:
                guard !state.isAddingCurrentLocation else { return .none }
                state.isAddingCurrentLocation = true
                return .run { send in
                    do {
                        let (lat, lon) = try await locationClient.requestLocation()
                        let cityName = try await weatherClient.reverseGeocode(lat, lon)
                        let snapshot = try await weatherClient.fetchWeather(lat, lon)
                        await send(.currentLocationCityLoaded(.success((
                            name: cityName,
                            temperature: snapshot.current.temperature,
                            weatherCode: snapshot.current.weatherCode
                        ))))
                    } catch {
                        await send(.currentLocationCityLoaded(.failure(error)))
                    }
                }
                .cancellable(id: AddingCurrentLocationID())

            case let .currentLocationCityLoaded(.success(result)):
                state.isAddingCurrentLocation = false
                let cityName = result.name
                guard !state.cities.contains(cityName) else { return .none }
                state.cities.append(cityName)
                state.cityWeather[cityName] = CityWeatherInfo(
                    temperature: "\(Int(result.temperature))°",
                    condition: WeatherCodeMapper.condition(for: result.weatherCode),
                    icon: WeatherCodeMapper.icon(for: result.weatherCode),
                    weatherCode: result.weatherCode
                )
                return .none

            case let .currentLocationCityLoaded(.failure(error)):
                state.isAddingCurrentLocation = false
                state.locationError = error.localizedDescription
                return .none

            case .dismissLocationError:
                state.locationError = nil
                return .none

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
                        let snapshot = try await self.weatherClient.fetchWeather(
                            location.latitude, location.longitude
                        )
                        let weatherInfo = CityWeatherInfo(
                            temperature: "\(Int(snapshot.current.temperature))°",
                            condition: WeatherCodeMapper.condition(for: snapshot.current.weatherCode),
                            icon: WeatherCodeMapper.icon(for: snapshot.current.weatherCode),
                            weatherCode: snapshot.current.weatherCode
                        )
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

    private func loadWeather(for city: String, send: Send<Action>) async {
        do {
            let location = try await weatherClient.geocode(city)
            let snapshot = try await weatherClient.fetchWeather(location.latitude, location.longitude)
            await send(.cityWeatherLoaded(city, .success((
                temperature: snapshot.current.temperature,
                weatherCode: snapshot.current.weatherCode
            ))))
        } catch {
            await send(.cityWeatherLoaded(city, .failure(error)))
        }
    }

    private struct SearchID: nonisolated Hashable {}

    private struct AddingCurrentLocationID: nonisolated Hashable {}
}
