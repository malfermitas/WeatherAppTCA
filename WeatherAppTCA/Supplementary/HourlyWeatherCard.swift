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
        ZStack {
            Color.black.opacity(0)
                .glassEffect(.clear, in: .containerRelative)
            
            VStack(spacing: 12) {
                Text(data.displayTime)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                
                Image(systemName: data.icon)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 30)
                    .symbolRenderingMode(.multicolor)
                    .font(.system(size: 24))
                
                Text("\(data.temp)°")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 12)
        }
        .containerShape(RoundedRectangle(cornerRadius: 20))
    }
}
