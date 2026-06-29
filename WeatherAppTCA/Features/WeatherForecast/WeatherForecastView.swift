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
            Color.bgDark.ignoresSafeArea()
            
            VStack {
                // Header
                HStack {
                    Button(action: { store.send(.goBack) }) {
                        Image(systemName: "chevron.left")
                    }
                    Spacer()
                    HStack {
                        Image(systemName: "calendar")
                        Text("7 days")
                    }
                    .font(.headline)
                    Spacer()
                    Image(systemName: "ellipsis")
                }
                .foregroundColor(.white)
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
                                    .foregroundColor(.gray)
                                HStack(alignment: .top, spacing: 0) {
                                    Text("\(tomorrow.meanTemp)")
                                        .font(.system(size: 60, weight: .bold))
                                    Text("°")
                                        .font(.title2)
                                        .padding(.top, 10)
                                }
                                Text(tomorrow.condition)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .foregroundColor(.white)
                        }
                        
                        Divider().background(Color.gray.opacity(0.3))
                        
                        HStack {
                            WeatherStatView(icon: "wind", value: store.wind, label: "Wind")
                            WeatherStatView(icon: "drop.fill", value: store.humidity, label: "Humidity")
                            WeatherStatView(icon: "cloud.rain.fill", value: store.rainChance, label: "Rain")
                        }
                    }
                    .padding()
                    .background(Color.cardDark.opacity(0.5))
                    .cornerRadius(30)
                    .padding(.horizontal)
                }
                
                // 7 Day List
                List {
                    ForEach(store.dailyData) { day in
                        HStack {
                            Text(day.day)
                                .frame(width: 40, alignment: .leading)
                            
                            HStack {
                                Image(systemName: day.icon)
                                    .symbolRenderingMode(.multicolor)
                                Text(day.condition)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            HStack(spacing: 12) {
                                Text("\(day.meanTemp)°")
                                    .fontWeight(.bold)
                            }
                        }
                        .foregroundColor(.white)
                        .padding(.vertical, 8)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .onTapGesture {
                            store.send(.dayTapped(day))
                        }
                    }
                }
                .listStyle(.plain)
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
