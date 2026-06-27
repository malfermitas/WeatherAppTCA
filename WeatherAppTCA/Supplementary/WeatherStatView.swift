//
//  WeatherStatView.swift
//  WeatherAppTCA
//
//  Created by Andrey Mityulin on 27.06.2026.
//

import SwiftUI

struct WeatherStatView: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.white.opacity(0.8))
                .font(.system(size: 18))
            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}
