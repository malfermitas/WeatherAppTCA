import SwiftUI
import ComposableArchitecture

struct ContentView: View {
    var body: some View {
        WeatherView(
            store: Store(initialState: WeatherFeature.State()) {
                WeatherFeature()
            }
        )
    }
}

#Preview {
    ContentView()
}
