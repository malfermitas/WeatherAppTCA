import SwiftUI
import ComposableArchitecture

struct ContentView: View {
    var body: some View {
        CitiesListView(store: Store(initialState: CitiesListFeature.State()) {
            CitiesListFeature()
        })
    }
}

#Preview {
    ContentView()
}
