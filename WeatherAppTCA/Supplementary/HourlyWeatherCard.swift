//
//  HourlyWeatherCard.swift
//  WeatherAppTCA
//
//  Created by Andrey Mityulin on 27.06.2026.
//

import SwiftUI

struct HourlyWeatherCard: View {
    let data: HourlyWeather
    
    var body: some View {
        VStack(spacing: 12) {
            Text(data.time)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
            
            Image(systemName: data.icon)
                .symbolRenderingMode(.multicolor)
                .font(.system(size: 24))
            
            Text("\(data.temp)°")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 12)
        .background(data.isSelected ? Color.accentBlue : Color.white.opacity(0.15))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(data.isSelected ? Color.white.opacity(0.5) : Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: data.isSelected ? Color.accentBlue.opacity(0.4) : Color.clear, radius: 8)
    }
}
