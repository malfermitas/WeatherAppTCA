//
//  Color+Ext.swift
//  WeatherAppTCA
//
//  Created by Andrey Mityulin on 27.06.2026.
//

import SwiftUI

extension Color {
    static let appBg = Color(red: 0.05, green: 0.07, blue: 0.12)
    static let bgDark = appBg // Backward compatibility
    static let cardDark = Color.white.opacity(0.1) // Backward compatibility
    static let glassBackground = Color.white.opacity(0.1)
    static let glassBorder = Color.white.opacity(0.2)
    static let accentBlue = Color(red: 0.3, green: 0.6, blue: 1.0)
    
    static func weatherGradient(for condition: String) -> LinearGradient {
        switch condition.lowercased() {
        case let c where c.contains("sun") || c.contains("clear"):
            return LinearGradient(colors: [Color(red: 0.4, green: 0.7, blue: 0.9), Color(red: 0.2, green: 0.5, blue: 0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case let c where c.contains("rain") || c.contains("storm"):
            return LinearGradient(colors: [Color(red: 0.2, green: 0.3, blue: 0.5), Color(red: 0.1, green: 0.2, blue: 0.4)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case let c where c.contains("cloud"):
            return LinearGradient(colors: [Color(red: 0.4, green: 0.4, blue: 0.5), Color(red: 0.3, green: 0.3, blue: 0.4)], startPoint: .topLeading, endPoint: .bottomTrailing)
        default:
            return LinearGradient(colors: [Color(red: 0.2, green: 0.4, blue: 0.7), Color(red: 0.1, green: 0.3, blue: 0.6)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}

struct GlassCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(.ultraThinMaterial)
            .cornerRadius(24)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.glassBorder, lineWidth: 1)
            )
    }
}

extension View {
    func glassCard() -> some View {
        self.modifier(GlassCardModifier())
    }
}
