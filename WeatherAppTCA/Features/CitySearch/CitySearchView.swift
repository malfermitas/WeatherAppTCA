import SwiftUI
import ComposableArchitecture

struct CitySearchView: View {
    @Bindable var store: StoreOf<CitiesListFeature>

    var body: some View {
        ZStack {
            backgroundGradient
            VStack(spacing: 0) {
                searchBar
                if store.state.isSearchLoading {
                    searchLoading
                } else if !store.state.searchResults.isEmpty {
                    searchResultsList
                } else if !store.state.searchText.isEmpty && !store.state.isSearchLoading {
                    searchEmpty
                } else {
                    searchPlaceholder
                }
            }
        }
        .navigationTitle("Add City")
        .navigationBarTitleDisplayMode(.inline)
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

    // MARK: - Search

    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.5))
            ZStack(alignment: .leading) {
                if store.state.searchText.isEmpty {
                    Text("Search for a city...")
                        .foregroundColor(.white.opacity(0.4))
                        .font(.system(size: 16))
                }
                TextField(
                    "",
                    text: Binding(
                        get: { store.state.searchText },
                        set: { store.send(.searchTextChanged($0)) }
                    )
                )
                .foregroundColor(.white)
                .font(.system(size: 16))
                .tint(.white)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                )
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private var searchLoading: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(.white)
            Text("Searching...")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var searchEmpty: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundColor(.white.opacity(0.3))
            Text("No results found")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
            Text("Try a different city name")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var searchPlaceholder: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 50))
                .foregroundColor(.white.opacity(0.2))
            Text("Type a city name to search")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var searchResultsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(store.state.searchResults) { result in
                    searchResultRow(result)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
        }
    }

    private func searchResultRow(_ result: CitiesListFeature.SearchResult) -> some View {
        Button {
            store.send(.addCityFromSearch(result))
        } label: {
            HStack(spacing: 14) {
                Image(systemName: result.weather?.icon ?? "cloud.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 2) {
                    Text(result.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    Text(result.weather?.condition ?? "Loading...")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.6))
                }

                Spacer()

                Text(result.weather?.temperature ?? "--")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        CitySearchView(store: Store(initialState: CitiesListFeature.State()) {
            CitiesListFeature()
        })
    }
}
