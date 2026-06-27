//
//  WeatherForecastView.swift
//  WeatherAppTCA
//
//  Created by Andrey Mityulin on 27.06.2026.
//

import SwiftUI

struct SevenDayForecastView: View {
    let dailyData = [
        DailyWeather(day: "Mon", icon: "cloud.rain.fill", condition: "Rainy", highTemp: 20, lowTemp: 14),
        DailyWeather(day: "Tue", icon: "cloud.sun.rain.fill", condition: "Rainy", highTemp: 22, lowTemp: 16),
        DailyWeather(day: "Wed", icon: "cloud.bolt.fill", condition: "Storm", highTemp: 19, lowTemp: 13),
        DailyWeather(day: "Thu", icon: "cloud.snow.fill", condition: "Slow", highTemp: 18, lowTemp: 12),
        DailyWeather(day: "Fri", icon: "bolt.fill", condition: "Thunder", highTemp: 23, lowTemp: 19),
        DailyWeather(day: "Sat", icon: "cloud.heavyrain.fill", condition: "Rainy", highTemp: 25, lowTemp: 17)
    ]
    
    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            
            VStack {
                // Header
                HStack {
                    Image(systemName: "chevron.left")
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
                VStack(spacing: 20) {
                    HStack(alignment: .center, spacing: 20) {
                        Image(systemName: "cloud.sun.rain.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 80)
                            .symbolRenderingMode(.multicolor)
                        
                        VStack(alignment: .leading) {
                            Text("Tomorrow")
                                .foregroundColor(.gray)
                            HStack(alignment: .top, spacing: 0) {
                                Text("20")
                                    .font(.system(size: 60, weight: .bold))
                                Text("/17°")
                                    .font(.title2)
                                    .padding(.top, 10)
                            }
                            Text("Rainy - Cloudy")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .foregroundColor(.white)
                    }
                    
                    Divider().background(Color.gray.opacity(0.3))
                    
                    HStack {
                        WeatherStatView(icon: "wind", value: "12 km/h", label: "Wind")
                        WeatherStatView(icon: "drop.fill", value: "22%", label: "Humidity")
                        WeatherStatView(icon: "cloud.rain.fill", value: "72%", label: "Rain")
                    }
                }
                .padding()
                .background(Color.cardDark.opacity(0.5))
                .cornerRadius(30)
                .padding(.horizontal)
                
                // 7 Day List
                List {
                    ForEach(dailyData) { day in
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
                                Text("+\(day.highTemp)°")
                                    .fontWeight(.bold)
                                Text("+\(day.lowTemp)°")
                                    .foregroundColor(.gray)
                            }
                        }
                        .foregroundColor(.white)
                        .padding(.vertical, 8)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
            }
        }
    }
}

#Preview {
    SevenDayForecastView()
}
