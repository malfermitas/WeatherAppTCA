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
                // Dynamic Background based on condition
                Color.weatherGradient(for: store.condition)
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // Custom Header
                    HStack {
                        Button(action: {
                        }) {
                            Image(systemName: "chevron.left")
                                .foregroundColor(.white)
                                .padding(10)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 2) {
                            Text(store.city)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                            Text(Date().formatted(date: .complete, time: .omitted))
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        Spacer()
                        
                        Button(action: {}) {
                            Image(systemName: "line.3.horizontal")
                                .foregroundColor(.white)
                                .padding(10)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 30) {
                            // Main Weather Section
                            HStack(spacing: 10) {
                                Image(systemName: store.hourlyData.first?.icon ?? "cloud.bolt.rain.fill")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(height: 160)
                                    .symbolRenderingMode(.multicolor)
                                    .shadow(color: .black.opacity(0.2), radius: 20)
                                
                                VStack(alignment: .leading) {
                                    Text(store.currentTemp)
                                        .font(.system(size: 80, weight: .bold))
                                        .foregroundColor(.white)
                                    
                                    Text(store.condition)
                                        .font(.title2)
                                        .fontWeight(.medium)
                                        .foregroundColor(.white.opacity(0.9))
                                }
                                .padding(.leading, 15)
                            }
                            .padding()
                            
                            // Stats Glass Card
                            HStack(spacing: 15) {
                                WeatherAdditionalInfoView(icon: "wind", value: store.wind, label: "Wind")
                                WeatherAdditionalInfoView(icon: "drop.fill", value: store.humidity, label: "Humidity")
                                WeatherAdditionalInfoView(icon: "cloud.heavyrain.fill", value: store.rainChance, label: "Rain")
                                    
                            }
                            .frame(height: 120)
                            .padding(.horizontal)
                            
                            // Forecast Section
                            VStack(alignment: .leading, spacing: 15) {
                                HStack {
                                    Text("Hourly Forecast")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Spacer()
                                }
                                .padding(.horizontal)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(store.hourlyData) { item in
                                            HourlyWeatherCard(data: item)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                            
                            VStack(alignment: .leading) {
                                HStack {
                                    Text("Weekly Forecast")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Spacer()
                                }
                                .padding(.horizontal)
                                
                                ScrollView(.vertical, showsIndicators: false) {
                                    VStack(spacing: 12) {
                                        ForEach(store.dailyWeatherForecast) { item in
                                            WeatherWeeklyInfoView(data: item)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                        }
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

struct WeatherAdditionalInfoView: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                .shadow(color: Color.white, radius: 2)

            VStack(spacing: 10) {
                Image(systemName: icon)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 40)
                    .foregroundColor(.white.opacity(0.8))
                    .font(.system(size: 20))
                Text(value)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Text(label)
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
    }
}

struct WeatherWeeklyInfoView: View {
    let data: DailyWeather
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                .shadow(color: Color.white, radius: 2)

            HStack(spacing: 10) {
                VStack(alignment: .leading) {
                    Text(data.day)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(data.weekday ?? "")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Image(systemName: data.icon)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .symbolRenderingMode(.multicolor)
                    .shadow(color: .black.opacity(0.2), radius: 20)
                    .frame(height: 40)
                    .font(.system(size: 20))
                
                Spacer()
                
                Text("\(data.meanTemp)°")
                    .font(.system(size: 35, weight: .semibold))
                    .foregroundColor(.white)
            }
            .padding()
        }
    }
}

#Preview {
    WeatherDashboardView(store: Store(initialState: WeatherDashboardFeature.State()) {
        WeatherDashboardFeature()
    })
}
