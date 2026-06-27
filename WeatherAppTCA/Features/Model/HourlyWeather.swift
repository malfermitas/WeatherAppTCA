//
//  HourlyWeather.swift
//  WeatherAppTCA
//
//  Created by Andrey Mityulin on 27.06.2026.
//

import Foundation

struct HourlyWeather: Identifiable {
    let id = UUID()
    let time: String
    let temp: Int
    let icon: String
    var isSelected: Bool = false
}
