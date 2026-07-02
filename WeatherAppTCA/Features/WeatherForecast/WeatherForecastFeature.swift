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
        var hourly: [HourlyWeatherModel] = []
        @Presents var selectedDay: SelectedDayWeatherFeature.State?

        init(
            city: String = "",
            dailyData: [DailyWeather] = [],
            tomorrowHighlight: DailyWeather? = nil,
            hourly: [HourlyWeatherModel] = []
        ) {
            self.city = city
            self.dailyData = dailyData
            self.tomorrowHighlight = tomorrowHighlight
            self.hourly = hourly
        }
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
                state.selectedDay = SelectedDayWeatherFeature.State(
                    city: state.city,
                    day: day,
                    hourly: state.hourly
                )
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
