import SwiftUI
import ComposableArchitecture

struct ContentView: View {
    var body: some View {
        WeatherDashboardView(store: Store(initialState: WeatherDashboardFeature.State()) {
            WeatherDashboardFeature()
        })
    }
}

#Preview {
    ContentView()
}
