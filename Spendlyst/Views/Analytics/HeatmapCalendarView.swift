//
//  HeatmapCalendarView.swift
//  Spendlyst
//
//  Created by Spendlyst AI on 20.11.2025.
//

import SwiftUI

struct HeatmapCalendarView: View {
    let data: [Date: Decimal]
    
    // Calendar configuration
    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    // We can keep S/M/T... static or localize them if strictly required, but usually these are standard.
    // Let's use localized weekday symbols if possible, or stick to English if acceptable.
    // For full localization we should use Calendar.current.shortWeekdaySymbols
    private var daysOfWeek: [String] {
        let symbols = Calendar.current.veryShortWeekdaySymbols
        return symbols // e.g., ["S", "M", "T", "W", "T", "F", "S"] depending on locale
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            Text("analytics.heatmap.title".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
            
            VStack(spacing: Constants.Spacing.s) {
                // Days of week header
                HStack {
                    ForEach(daysOfWeek, id: \.self) { day in
                        Text(day)
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.spendlystTextSecondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                
                // Calendar Grid
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(daysInMonth(), id: \.self) { date in
                        if let date = date {
                            dayCell(date: date)
                        } else {
                            Color.clear.frame(height: 30)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity),
                radius: Constants.Shadow.cardRadius,
                x: 0, y: Constants.Shadow.cardY)
    }
    
    private func dayCell(date: Date) -> some View {
        let amount = data[calendar.startOfDay(for: date)] ?? 0
        let intensity = calculateIntensity(amount: amount)
        
        return ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(colorForIntensity(intensity))
                .frame(height: 30)
            
            Text("\(calendar.component(.day, from: date))")
                .font(.caption2)
                .foregroundColor(intensity > 0 ? .white : .spendlystTextPrimary)
        }
    }
    
    // Generate days for the current month to display
    private func daysInMonth() -> [Date?] {
        let now = Date()
        guard let monthInterval = calendar.dateInterval(of: .month, for: now) else { return [] }
        
        let firstDayOfMonth = monthInterval.start
        let startWeekday = calendar.component(.weekday, from: firstDayOfMonth)
        let range = calendar.range(of: .day, in: .month, for: now)!
        
        var days: [Date?] = Array(repeating: nil, count: startWeekday - 1)
        
        for day in 1...range.count {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth) {
                days.append(date)
            }
        }
        
        return days
    }
    
    // Calculate normalized intensity (0.0 to 1.0) based on spending
    private func calculateIntensity(amount: Decimal) -> Double {
        guard amount > 0 else { return 0 }
        // Simple logic: Cap at 1000 for max intensity (can be dynamic based on average)
        // A better approach would be to find the max value in the dataset and normalize
        let maxSpend: Decimal = 2000
        return min(Double(truncating: amount as NSNumber) / Double(truncating: maxSpend as NSNumber), 1.0)
    }
    
    private func colorForIntensity(_ intensity: Double) -> Color {
        if intensity == 0 {
            return Color.spendlystBackground // No spend
        } else if intensity < 0.3 {
            return Color.green.opacity(0.7) // Low spend
        } else if intensity < 0.6 {
            return Color.orange.opacity(0.8) // Medium spend
        } else {
            return Color.red.opacity(0.9) // High spend
        }
    }
}
