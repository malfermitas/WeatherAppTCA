//
//  WeatherForecastView.swift
//  WeatherAppTCA
//
//  Created by Andrey Mityulin on 27.06.2026.
//

import SwiftUI
import ComposableArchitecture

struct SevenDayForecastView: View {
    @Bindable var store: StoreOf<WeatherForecastFeature>
    
    var body: some View {
        ZStack {
            Color.appBg.ignoresSafeArea()
            
            VStack {
                // Header
                HStack {
                    Button(action: { store.send(.goBack) }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .padding(10)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    Spacer()
                    Text("7-Day Forecast")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: {}) {
                        Image(systemName: "ellipsis")
                            .foregroundColor(.white)
                            .padding(10)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                }
                .padding()
                
                // Tomorrow Highlight Card
                if let tomorrow = store.tomorrowHighlight {
                    VStack(spacing: 20) {
                        HStack(alignment: .center, spacing: 20) {
                            Image(systemName: tomorrow.icon)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 80)
                                .symbolRenderingMode(.multicolor)
                            
                            VStack(alignment: .leading) {
                                Text("Tomorrow")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.6))
                                HStack(alignment: .top, spacing: 0) {
                                    Text("\(tomorrow.meanTemp)")
                                        .font(.system(size: 60, weight: .bold))
                                    Text("°")
                                        .font(.title2)
                                        .padding(.top, 10)
                                }
                                Text(tomorrow.condition)
                                    .font(.body)
                                    .foregroundColor(.white.opacity(0.9))
                            }
                            .foregroundColor(.white)
                        }
                        
                        Divider().background(Color.white.opacity(0.2))
                        
                        HStack(spacing: 20) {
                            WeatherStatView(icon: "wind", value: store.wind, label: "Wind")
                            WeatherStatView(icon: "drop.fill", value: store.humidity, label: "Humidity")
                            WeatherStatView(icon: "cloud.rain.fill", value: store.rainChance, label: "Rain")
                        }
                    }
                    .glassCard()
                    .padding(.horizontal)
                }
                
                // 7 Day List
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(store.dailyData) { day in
                            HStack {
                                Text(day.formattedDate)
                                    .frame(width: 100, alignment: .leading)
                                    .font(.system(size: 16, weight: .medium))
                                
                                HStack {
                                    Image(systemName: day.icon)
                                        .symbolRenderingMode(.multicolor)
                                    Text(day.condition)
                                        .font(.system(size: 14))
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                
                                Text("\(day.meanTemp)°")
                                    .font(.system(size: 18, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .padding()
                            .glassCard()
                            .onTapGesture {
                                store.send(.dayTapped(day))
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                }
            }
        }
        .sheet(item: $store.scope(state: \.$selectedDay, action: \.selectedDay)) { store in
            SelectedDayWeatherView(store: store)
        }
    }
}

#Preview {
    SevenDayForecastView(store: Store(initialState: WeatherForecastFeature.State()) {
        WeatherForecastFeature()
    })
}
