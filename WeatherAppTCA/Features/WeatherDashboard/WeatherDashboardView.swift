//
//  WeatherDashboardView.swift
//  WeatherAppTCA
//
//  Created by Andrey Mityulin on 27.06.2026.
//

import SwiftUI
import ComposableArchitecture

struct WeatherDashboardView: View {
    @Bindable var store: StoreOf<WeatherDashboardFeature>
    
    var body: some View {
        NavigationStack(path: $store.scope(state: \.path, action: \.path)) {
            ZStack {
                Color.bgDark.ignoresSafeArea()
                
                
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        Image(systemName: "square.grid.2x2.fill")
                        Spacer()
                        HStack(spacing: 4) {
                            Image(systemName: "mappin")
                            Text(store.city)
                        }
                        .font(.headline)
                        Spacer()
                        Image(systemName: "ellipsis")
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal)
                    
                    ScrollView {
                        Spacer()
                        HStack {
                            // Main Weather Icon
                            Image(systemName: store.hourlyData.first?.icon ?? "cloud.bolt.rain.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(height: 120)
                                .symbolRenderingMode(.multicolor)
                                .shadow(color: .yellow.opacity(0.3), radius: 20)
                            
                            // Temp & Description
                            VStack(alignment: .leading, spacing: 0) {
                                Text(store.currentTemp)
                                    .font(.system(size: 70, weight: .bold))
                                    .foregroundColor(.white)
                                Text(store.condition)
                                    .font(.title3)
                                    .foregroundColor(.gray)
                            }
                            .padding(.leading, 25)
                        }
                        .padding()
                        
                        // Stats Card
                        HStack {
                            WeatherStatView(icon: "wind", value: store.wind, label: "Wind")
                            WeatherStatView(icon: "drop.fill", value: store.humidity, label: "Humidity")
                            WeatherStatView(icon: "cloud.heavyrain.fill", value: store.rainChance, label: "Rain")
                        }
                        .padding()
                        .background(Color.cardDark.opacity(0.5))
                        .cornerRadius(20)
                        .padding(.horizontal)
                        
                        // Today Forecast Header
                        HStack {
                            Text("Today")
                                .font(.headline)
                                .foregroundColor(.white)
                            Spacer()
                            Button("7 days >") {
                                store.send(.openForecast)
                            }
                            .font(.caption)
                            .foregroundColor(.gray)
                        }
                        .padding(.horizontal)
                        .padding(.top, 10)
                        
                        // Hourly ScrollView
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(store.hourlyData) { item in
                                    HourlyWeatherCard(data: item)
                                        .onTapGesture {
                                            store.send(.hourlyItemTapped(item))
                                        }
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        Spacer()
                    }
                }
            }
            .onAppear {
                store.send(.onAppear)
            }
        } destination: { store in
            switch store.case {
            case let .forecast(store):
                SevenDayForecastView(store: store)
            }
        }
    }
}

#Preview {
    WeatherDashboardView(store: Store(initialState: WeatherDashboardFeature.State()) {
        WeatherDashboardFeature()
    })
}
