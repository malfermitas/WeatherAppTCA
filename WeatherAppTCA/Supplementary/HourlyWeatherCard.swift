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
            Text("\(data.temp)°")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            
            Image(systemName: data.icon)
                .symbolRenderingMode(.multicolor)
                .font(.system(size: 24))
            
            Text(data.time)
                .font(.system(size: 12))
                .foregroundColor(.gray)
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .background(data.isSelected ? Color.accentBlue : Color.cardDark.opacity(0.3))
        .cornerRadius(25)
        .overlay(
            RoundedRectangle(cornerRadius: 25)
                .stroke(data.isSelected ? Color.white.opacity(0.3) : Color.clear, lineWidth: 1)
        )
        .shadow(color: data.isSelected ? Color.accentBlue.opacity(0.5) : Color.clear, radius: 10)
    }
}
