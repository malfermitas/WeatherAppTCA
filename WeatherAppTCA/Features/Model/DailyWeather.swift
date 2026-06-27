//
//  DailyWeather.swift
//  WeatherAppTCA
//
//  Created by Andrey Mityulin on 27.06.2026.
//

import Foundation

struct DailyWeather: Identifiable {
    let id = UUID()
    let day: String
    let icon: String
    let condition: String
    let highTemp: Int
    let lowTemp: Int
}
