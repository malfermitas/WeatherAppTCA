import SwiftUI
import ComposableArchitecture

struct WeatherView: View {
    let store: StoreOf<WeatherFeature>

    var body: some View {
        VStack(spacing: 20) {
            TextField("Enter city", text: Binding(
                get: { store.city },
                set: { store.send(.cityChanged($0)) }
            ))
            .textFieldStyle(.roundedBorder)
            .padding()

            Button("Get Weather") {
                store.send(.fetchWeather)
            }
            .buttonStyle(.borderedProminent)

            if store.isLoading {
                ProgressView()
            } else {
                Text(store.weather)
                    .font(.title)
            }
            
            Spacer()
        }
        .padding()
    }
}
