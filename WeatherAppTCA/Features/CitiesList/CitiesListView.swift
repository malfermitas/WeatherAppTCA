import SwiftUI
import ComposableArchitecture

struct CitiesListView: View {
    @Bindable var store: StoreOf<CitiesListFeature>

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationStack(path: $store.scope(state: \.path, action: \.path)) {
            ZStack {
                backgroundGradient
                citiesGrid
            }
            .navigationTitle("Cities")
            .toolbar { toolbarContent }
            .onAppear {
                store.send(.onAppear)
            }
            .sheet(isPresented: Binding(
                get: { store.state.isSearchPresented },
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
        LinearGradient(
            colors: [
                Color(red: 0.15, green: 0.2, blue: 0.35),
                Color(red: 0.05, green: 0.07, blue: 0.12)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    // MARK: - Cities Grid

    private var citiesGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(store.state.cities, id: \.self) { city in
                    cityCell(city)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
    }

    private func cityCell(_ city: String) -> some View {
        let weather = store.state.cityWeather[city]
        return Button {
            store.send(.cityTapped(city))
        } label: {
            ZStack {
                Color.weatherGradient(for: weather?.condition ?? "")
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .glassEffect(.regular, in: .containerRelative)
                
                VStack(spacing: 5) {
                    Spacer()
                    Text(city)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(1)
                    Image(systemName: weather?.icon ?? "cloud.fill")
                        .font(.system(size: 45))
                        .foregroundStyle(.white)
                        .shadow(color: .blue.opacity(0.6), radius: 8)
                    Text(weather?.temperature ?? "--")
                        .font(.system(size: 35, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text(weather?.condition ?? "Loading...")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                        .lineLimit(1)
                    Spacer()
                }
            }
            .containerShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) {
                if let index = store.state.cities.firstIndex(of: city) {
                    store.send(.removeCity(atOffsets: IndexSet(integer: index)))
                }
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                store.send(.presentSearch)
            } label: {
                Image(systemName: "plus")
                    .foregroundColor(.white)
            }
        }
    }
}

#Preview {
    CitiesListView(store: Store(initialState: CitiesListFeature.State()) {
        CitiesListFeature()
    })
}
