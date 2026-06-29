import SwiftUI
import ComposableArchitecture

struct SelectedDayWeatherView: View {
    let store: StoreOf<SelectedDayWeatherFeature>
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                HStack {
                    Button(action: { store.send(.close) }) {
                        Image(systemName: "chevron.left")
                    }
                    Spacer()
                    Text(formatDateString(store.day.day))
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "ellipsis")
                }
                .padding(.horizontal)
                
                // Main Weather Icon
                Image(systemName: store.day.icon)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 120)
                    .symbolRenderingMode(.multicolor)
                
                // Temp & Description
                VStack(spacing: 0) {
                    Text("\(store.day.meanTemp)°")
                        .font(.system(size: 60, weight: .bold))
                        .foregroundColor(.white)
                    Text(store.day.condition)
                        .font(.title3)
                        .foregroundColor(.gray)
                }
                
                // Periods Grid
                LazyVGrid(columns: columns, spacing: 15) {
                    ForEach(store.periods) { period in
                        VStack(spacing: 10) {
                            Text(period.title)
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            // Show first item in period as representative
                            if let first = period.items.first {
                                Image(systemName: first.icon)
                                    .symbolRenderingMode(.multicolor)
                                Text("\(first.temp)°")
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(Color.cardDark.opacity(0.5))
                        .cornerRadius(15)
                    }
                }
                .padding(.horizontal)
                
                Spacer()
            }
        }
        .onAppear {
            store.send(.onAppear)
        }
    }
    
    private func formatDateString(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: dateString) else { return dateString }
        
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: date)
    }
}

#Preview {
    SelectedDayWeatherView(store: Store(initialState: SelectedDayWeatherFeature.State(
        city: "Minsk",
        day: DailyWeather(day: "2026-06-28", icon: "sun.max.fill", condition: "Clear sky", meanTemp: 25)
    )) {
        SelectedDayWeatherFeature()
    })
}
