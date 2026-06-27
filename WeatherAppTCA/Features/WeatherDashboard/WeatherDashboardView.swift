//
//  WeatherDashboardView.swift
//  WeatherAppTCA
//
//  Created by Andrey Mityulin on 27.06.2026.
//

import SwiftUI

struct WeatherDashboardView: View {
    let hourlyData = [
        HourlyWeather(time: "10:00", temp: 23, icon: "cloud.sun.rain.fill"),
        HourlyWeather(time: "11:00", temp: 21, icon: "cloud.bolt.fill", isSelected: true),
        HourlyWeather(time: "12:00", temp: 22, icon: "cloud.sun.fill"),
        HourlyWeather(time: "01:00", temp: 19, icon: "moon.stars.fill")
    ]
    
    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                HStack {
                    Image(systemName: "square.grid.2x2.fill")
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "mappin")
                        Text("Minsk")
                    }
                    .font(.headline)
                    Spacer()
                    Image(systemName: "ellipsis")
                }
                .foregroundColor(.white)
                .padding(.horizontal)
                
                // Updating Tag
                Text("• Updating")
                    .font(.caption2)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().stroke(Color.gray, lineWidth: 1))
                    .foregroundColor(.gray)
                
                Spacer()
                
                // Main Weather Icon (Placeholder for 3D asset)
                Image(systemName: "cloud.bolt.rain.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 180)
                    .symbolRenderingMode(.multicolor)
                    .shadow(color: .yellow.opacity(0.3), radius: 20)
                
                // Temp & Description
                VStack(spacing: 0) {
                    Text("23°")
                        .font(.system(size: 100, weight: .bold))
                        .foregroundColor(.white)
                    Text("Thunderclouds")
                        .font(.title3)
                        .foregroundColor(.gray)
                }
                
                // Stats Card
                HStack {
                    WeatherStatView(icon: "wind", value: "13 km/h", label: "Wind")
                    WeatherStatView(icon: "drop.fill", value: "24%", label: "Humidity")
                    WeatherStatView(icon: "cloud.heavyrain.fill", value: "87%", label: "Rain")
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
                    Text("7 days >")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                // Hourly ScrollView
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ForEach(hourlyData) { item in
                            HourlyWeatherCard(data: item)
                        }
                    }
                    .padding(.horizontal)
                }
                
                Spacer()
            }
        }
    }
}

#Preview {
    WeatherDashboardView()
}
