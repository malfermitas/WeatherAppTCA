import ComposableArchitecture
import Foundation

@Reducer
struct WeatherForecastFeature {
    @ObservableState
    struct State: Equatable {
        var city: String = ""
        var dailyData: [DailyWeather] = []
        var tomorrowHighlight: DailyWeather?
        var wind: String = "--"
        var humidity: String = "--"
        var rainChance: String = "--"
        @Presents var selectedDay: SelectedDayWeatherFeature.State?
    }

    enum Action {
        case goBack
        case setDailyWeather([DailyWeatherModel], city: String)
        case dayTapped(DailyWeather)
        case selectedDay(PresentationAction<SelectedDayWeatherFeature.Action>)
    }

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .goBack:
                return .none
                
            case let .setDailyWeather(models, city):
                state.city = city
                state.dailyData = models.map { model in
                    DailyWeather(model: model, weekday: nil)
                }
                state.tomorrowHighlight = state.dailyData.count > 1 ? state.dailyData[1] : state.dailyData.first
                return .none
                
            case let .dayTapped(day):
                state.selectedDay = SelectedDayWeatherFeature.State(city: state.city, day: day)
                return .none
                
            case .selectedDay:
                return .none
            }
        }
        .ifLet(\.$selectedDay, action: \.selectedDay) {
            SelectedDayWeatherFeature()
        }
    }
}
