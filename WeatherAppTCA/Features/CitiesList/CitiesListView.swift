import SwiftUI
import ComposableArchitecture

struct CitiesListView: View {
    @Bindable var store: StoreOf<CitiesListFeature>

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    @ScaledMetric(relativeTo: .headline) private var cityNameSize: CGFloat = 20
    @ScaledMetric(relativeTo: .largeTitle) private var temperatureSize: CGFloat = 36
    @ScaledMetric(relativeTo: .subheadline) private var conditionSize: CGFloat = 15
    @ScaledMetric(relativeTo: .largeTitle) private var iconHeight: CGFloat = 48

    var body: some View {
        NavigationStack(path: $store.scope(state: \.path, action: \.path)) {
            ZStack {
                backgroundGradient

                VStack(spacing: 24) {
                    header

                    if store.cities.isEmpty {
                        Spacer()
                        emptyState
                        Spacer()
                    } else {
                        citiesScroll
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .alert(
                "Couldn't Add Location",
                isPresented: Binding(
                    get: { store.locationError != nil },
                    set: { if !$0 { store.send(.dismissLocationError) } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(store.locationError ?? "")
            }
            .sensoryFeedback(.selection, trigger: store.path.count)
            .onChange(of: store.locationError) { _, newValue in
                guard newValue != nil else { return }
                UINotificationFeedbackGenerator().notificationOccurred(.error)
            }
            .onAppear {
                store.send(.onAppear)
            }
            .sheet(isPresented: Binding(
                get: { store.isSearchPresented },
                set: { if !$0 { store.send(.dismissSearch) } }
            )) {
                NavigationStack {
                    CitySearchView(store: store)
                        .toolbar {
                            ToolbarItem(placement: .navigationBarLeading) {
                                Button("Cancel") {
                                    store.send(.dismissSearch)
                                }
                                .foregroundColor(.white)
                            }
                        }
                }
            }
        } destination: { store in
            switch store.state {
            case .dashboard:
                if let store = store.scope(state: \.dashboard, action: \.dashboard) {
                    WeatherDashboardView(store: store)
                }
            }
        }
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        let condition = store.cities.first.flatMap { store.cityWeather[$0]?.condition } ?? ""
        return Color.weatherGradient(for: condition)
            .ignoresSafeArea()
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            headerButton(
                icon: "location.fill",
                isLoading: store.isAddingCurrentLocation
            ) {
                store.send(.addCityByCurrentLocation)
            }
            .accessibilityLabel(
                store.isAddingCurrentLocation
                    ? "Adding current location"
                    : "Use my current location"
            )
            .accessibilityHint("Adds the city for where you are now")
            .disabled(store.isAddingCurrentLocation)

            Spacer()

            VStack(spacing: 2) {
                Text("My Cities")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                Text(cityCountText)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white.opacity(0.7))
            }

            Spacer()

            headerButton(icon: "plus", isLoading: false) {
                store.send(.presentSearch)
            }
            .accessibilityLabel("Add city")
            .accessibilityHint("Opens city search")
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    private func headerButton(
        icon: String,
        isLoading: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 44, height: 44)

                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .frame(width: 44, height: 44)
        }
    }

    private var cityCountText: String {
        let count = store.cities.count
        return "\(count) \(count == 1 ? "city" : "cities")"
    }

    // MARK: - Cities Grid

    private var citiesScroll: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(store.cities, id: \.self) { city in
                    cityCell(city)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .refreshable {
            await store.send(.refresh).finish()
        }
    }

    private func cityCell(_ city: String) -> some View {
        let weather = store.cityWeather[city]
        let isLoading = weather == nil
        let isFailed = weather?.condition == "Unavailable"

        return Button {
            if isFailed {
                store.send(.retryWeather(city))
            } else if !isLoading {
                store.send(.cityTapped(city))
            }
        } label: {
            ZStack {
                Color.black.opacity(0)
                    .glassEffect(.clear, in: .containerRelative)

                VStack(spacing: 8) {
                    Text(city)
                        .font(.system(size: cityNameSize, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                    Image(systemName: weather?.icon ?? "cloud.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: iconHeight)
                        .symbolRenderingMode(.multicolor)
                        .shadow(color: .black.opacity(0.2), radius: 12)

                    if isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text(weather?.temperature ?? "--")
                            .font(.system(size: temperatureSize, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }

                    Text(failedOrConditionText(isFailed: isFailed, weather: weather))
                        .font(.system(size: conditionSize, weight: .medium))
                        .foregroundColor(.white.opacity(isFailed ? 0.9 : 0.6))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(.vertical, 18)
                .padding(.horizontal, 8)
            }
            .containerShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel(for: city, weather: weather))
        .accessibilityValue(isLoading ? "Loading" : (weather?.temperature ?? ""))
        .accessibilityHint(isFailed ? "Double tap to retry" : "Double tap to view forecast")
        .contextMenu {
            Button(role: .destructive) {
                if let index = store.cities.firstIndex(of: city) {
                    store.send(.removeCity(atOffsets: IndexSet(integer: index)))
                }
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .accessibilityAction(named: "Delete") {
            if let index = store.cities.firstIndex(of: city) {
                store.send(.removeCity(atOffsets: IndexSet(integer: index)))
            }
        }
    }

    private func failedOrConditionText(isFailed: Bool, weather: CitiesListFeature.CityWeatherInfo?) -> String {
        if isFailed { return "Tap to retry" }
        return weather?.condition ?? "Loading…"
    }

    private func accessibilityLabel(for city: String, weather: CitiesListFeature.CityWeatherInfo?) -> String {
        switch weather {
        case nil:
            return city
        case let info? where info.condition == "Unavailable":
            return "\(city), weather unavailable"
        case let info?:
            return "\(city), \(info.condition)"
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "cloud.sun.fill")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 80)
                .symbolRenderingMode(.multicolor)
                .shadow(color: .black.opacity(0.2), radius: 12)

            VStack(spacing: 8) {
                Text("No cities yet")
                    .font(.title2.weight(.semibold))
                    .foregroundColor(.white)
                Text("Add a city to see its weather.")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
            }

            Button {
                store.send(.presentSearch)
            } label: {
                Label("Add a city", systemImage: "plus")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial, in: Capsule())
            }
            .accessibilityHint("Opens city search")
        }
        .padding(.horizontal, 32)
    }
}

#Preview {
    CitiesListView(store: Store(initialState: CitiesListFeature.State()) {
        CitiesListFeature()
    })
}
