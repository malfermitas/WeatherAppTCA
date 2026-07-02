import SwiftUI
import ComposableArchitecture

struct SelectedDayWeatherView: View {
    let store: StoreOf<SelectedDayWeatherFeature>

    @ScaledMetric(relativeTo: .largeTitle) private var mainIconHeight: CGFloat = 140
    @ScaledMetric(relativeTo: .largeTitle) private var temperatureSize: CGFloat = 64

    private let periodColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ZStack {
            Color.weatherGradient(for: store.day.condition)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                header

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        mainWeather
                        dailyStatsRow
                        hourlyStatsRow

                        if !store.periods.isEmpty {
                            periodsSection
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            store.send(.onAppear)
        }
    }

    // MARK: - Header

    private var header: some View {
        ZStack {
            VStack(spacing: 2) {
                Text(store.day.weekday ?? store.day.formattedDate)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                if store.day.weekday != nil {
                    Text(store.day.formattedDate)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white.opacity(0.7))
                }
            }

            HStack {
                circularButton(icon: "chevron.left") {
                    store.send(.close)
                }
                .accessibilityLabel("Close")
                .accessibilityHint("Dismisses this screen")
                Spacer()
            }
            .padding(.horizontal)
        }
        .padding(.top, 10)
    }

    private func circularButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .foregroundColor(.white)
                .padding(10)
                .background(.ultraThinMaterial)
                .clipShape(Circle())
        }
    }

    // MARK: - Main Weather

    private var mainWeather: some View {
        HStack(spacing: 15) {
            Image(systemName: store.day.icon)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: mainIconHeight)
                .symbolRenderingMode(.multicolor)
                .shadow(color: .black.opacity(0.2), radius: 20)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(store.day.meanTemp)°")
                    .font(.system(size: temperatureSize, weight: .bold))
                    .foregroundColor(.white)
                Text(store.day.condition)
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(store.day.condition), \(store.day.meanTemp) degrees")
    }

    // MARK: - Stats Rows

    private var dailyStatsRow: some View {
        HStack(spacing: 15) {
            WeatherAdditionalInfoView(icon: "sunrise.fill", value: store.day.sunrise, label: "Sunrise")
            WeatherAdditionalInfoView(icon: "sunset.fill", value: store.day.sunset, label: "Sunset")
            WeatherAdditionalInfoView(icon: "sun.max.fill", value: uvText, label: "UV Index")
        }
        .frame(height: 120)
    }

    private var hourlyStatsRow: some View {
        HStack(spacing: 15) {
            WeatherAdditionalInfoView(icon: "wind", value: store.wind, label: "Wind")
            WeatherAdditionalInfoView(icon: "drop.fill", value: store.humidity, label: "Humidity")
            WeatherAdditionalInfoView(icon: "cloud.rain.fill", value: store.rainChance, label: "Rain")
        }
        .frame(height: 120)
    }

    private var uvText: String {
        "\(Int(store.day.uvIndexMax))"
    }

    // MARK: - Periods Grid

    private var periodsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Time of Day")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
            }

            LazyVGrid(columns: periodColumns, spacing: 12) {
                ForEach(store.periods) { period in
                    periodCard(period)
                }
            }
        }
    }

    private func periodCard(_ period: PeriodWeather) -> some View {
        ZStack {
            Color.black.opacity(0)
                .glassEffect(.clear, in: .containerRelative)

            VStack(spacing: 10) {
                Text(period.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white.opacity(0.8))

                if let first = period.items.first {
                    Image(systemName: first.icon)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 36)
                        .symbolRenderingMode(.multicolor)
                        .shadow(color: .black.opacity(0.2), radius: 8)

                    Text("\(first.temp)°")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "cloud.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.white.opacity(0.6))
                    Text("--")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .padding(.vertical, 14)
        }
        .containerShape(RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(periodAccessibilityLabel(period))
    }

    private func periodAccessibilityLabel(_ period: PeriodWeather) -> String {
        guard let first = period.items.first else { return period.title }
        return "\(period.title), \(first.temp) degrees"
    }
}

#Preview {
    SelectedDayWeatherView(store: Store(initialState: SelectedDayWeatherFeature.State(
        city: "Minsk",
        day: DailyWeather(day: "2026-06-28", weekday: "Sunday", icon: "sun.max.fill", condition: "Clear sky", meanTemp: 25)
    )) {
        SelectedDayWeatherFeature()
    })
}
