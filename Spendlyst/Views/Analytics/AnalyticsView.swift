//
//  AnalyticsView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 16.11.2025.
//

import SwiftUI

struct AnalyticsView: View {
    @StateObject private var viewModel = AnalyticsViewModel()
    
    var body: some View {
        ZStack {
            Color.spendlystBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: Constants.Spacing.l) {
                    header
                    rangeChips
                    summaryCards
                    trendCard
                    breakdownCard
                    tipsCard
                }
                .padding(.horizontal, Constants.Padding.l)
                .padding(.vertical, Constants.Padding.l)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var header: some View {
        HStack {
            Text("analytics.title".localized)
                .font(.spendlystTitle)
                .foregroundColor(.spendlystTextPrimary)
            Spacer()
        }
    }
    
    private var rangeChips: some View {
        HStack(spacing: Constants.Spacing.s) {
            chip(text: "analytics.range.thisWeek".localized, selected: viewModel.range == .week) { viewModel.range = .week }
            chip(text: "analytics.range.thisMonth".localized, selected: viewModel.range == .month) { viewModel.range = .month }
            chip(text: "analytics.range.thisYear".localized, selected: viewModel.range == .year) { viewModel.range = .year }
            Spacer()
        }
    }
    
    private func chip(text: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(.spendlystCaption)
                .foregroundColor(selected ? .white : .spendlystTextPrimary)
                .padding(.horizontal, Constants.Padding.m)
                .padding(.vertical, Constants.Padding.s)
                .background(selected ? Color.spendlystPrimary : Color.spendlystCardBackground)
                .cornerRadius(Constants.CornerRadius.l)
                .overlay(RoundedRectangle(cornerRadius: Constants.CornerRadius.l).stroke(Color.spendlystDivider, lineWidth: selected ? 0 : 1))
        }
    }
    
    private var summaryCards: some View {
        HStack(spacing: Constants.Spacing.m) {
            summaryCard(title: "analytics.totalSpent".localized, value: viewModel.totalSpent.formatted(), color: .red)
            summaryCard(title: "analytics.totalIncome".localized, value: viewModel.totalIncome.formatted(), color: .green)
        }
    }
    
    private func summaryCard(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text(title).font(.spendlystSubheadline).foregroundColor(.spendlystTextSecondary)
            Text(value).font(.spendlystHeadline).foregroundColor(color)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity), radius: Constants.Shadow.cardRadius, x: 0, y: Constants.Shadow.cardY)
    }
    
    private var trendCard: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            Text("analytics.spendingTrend".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
            GeometryReader { geo in
                let height: CGFloat = 160
                let width: CGFloat = geo.size.width
                let values = viewModel.weeklyBuckets
                let maxVal = max(values.max() ?? 1, 1)
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: Constants.CornerRadius.s)
                        .fill(LinearGradient(colors: [.red.opacity(0.15), .clear], startPoint: .top, endPoint: .bottom))
                        .frame(height: height)
                        .overlay(
                            // Y grid lines
                            VStack {
                                Spacer()
                                Divider().background(Color.spendlystDivider)
                                Spacer()
                                Divider().background(Color.spendlystDivider)
                                Spacer()
                                Divider().background(Color.spendlystDivider)
                            }
                        )
                    Path { path in
                        let step = width / CGFloat(max(values.count - 1, 1))
                        for (idx, val) in values.enumerated() {
                            let x = CGFloat(idx) * step
                            let y = height - (CGFloat(val) / CGFloat(maxVal)) * (height - 20) - 10
                            if idx == 0 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                    .stroke(Color.red, lineWidth: 2)
                    
                    // Y-axis labels (0, mid, max)
                    VStack {
                        Text("\(Int(maxVal))")
                            .font(.spendlystCaption)
                            .foregroundColor(.spendlystTextSecondary)
                            .padding(.leading, Constants.Padding.s)
                        Spacer()
                        Text("\(Int(maxVal/2))")
                            .font(.spendlystCaption)
                            .foregroundColor(.spendlystTextSecondary)
                            .padding(.leading, Constants.Padding.s)
                        Spacer()
                        Text("0")
                            .font(.spendlystCaption)
                            .foregroundColor(.spendlystTextSecondary)
                            .padding(.leading, Constants.Padding.s)
                    }
                }
            }
            .frame(height: 160)
            // X-axis labels (W1..Wn)
            HStack {
                let labels = viewModel.chartLabels
                ForEach(labels.indices, id: \.self) { i in
                    Text(labels[i])
                        .font(.spendlystCaption)
                        .foregroundColor(.spendlystTextSecondary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity), radius: Constants.Shadow.cardRadius, x: 0, y: Constants.Shadow.cardY)
    }
    
    private var breakdownCard: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.m) {
            Text("analytics.categoryBreakdown".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
            HStack {
                // Donut using real proportions
                ZStack {
                    Circle().stroke(Color.spendlystDivider, lineWidth: 12).frame(width: 160, height: 160)
                    let data = viewModel.categoryBreakdown
                    let total = max(data.map { $0.value }.reduce(0, +), 1)
                    ForEach(0..<data.count, id: \.self) { idx in
                        let startFrac = data.prefix(idx).map { $0.value }.reduce(0, +) / total
                        let endFrac = startFrac + (data[idx].value / total)
                        Circle()
                            .trim(from: CGFloat(startFrac), to: CGFloat(endFrac))
                            .stroke(colorForIndex(idx), lineWidth: 12)
                            .frame(width: 160, height: 160)
                            .rotationEffect(.degrees(-90))
                    }
                    VStack {
                        Text("Total").font(.spendlystCaption).foregroundColor(.spendlystTextSecondary)
                        Text(viewModel.totalSpent.formatted()).font(.spendlystHeadline)
                    }
                }
                Spacer()
                VStack(alignment: .leading, spacing: Constants.Spacing.s) {
                    ForEach(Array(viewModel.categoryBreakdown.enumerated()), id: \.offset) { idx, item in
                        HStack(spacing: Constants.Spacing.s) {
                            Circle().fill(colorForIndex(idx)).frame(width: 10, height: 10)
                            Text("\(item.name) (\(Int(item.value)))").font(.spendlystCaption).foregroundColor(.spendlystTextSecondary)
                        }
                    }
                }
                Spacer()
            }
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity), radius: Constants.Shadow.cardRadius, x: 0, y: Constants.Shadow.cardY)
    }
    
    private var tipsCard: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text("analytics.tips.title".localized)
                .font(.spendlystHeadline)
                .foregroundColor(.spendlystTextPrimary)
            Text("You've spent 20% less on dining out this month! Keep it up.".localized)
                .font(.spendlystBody)
                .foregroundColor(.spendlystTextSecondary)
            HStack {
                Spacer()
                Button("analytics.tips.learnMore".localized) {}
                    .font(.spendlystSubheadline)
                    .foregroundColor(.spendlystPrimary)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .padding()
        .background(Color.spendlystCardBackground)
        .cornerRadius(Constants.CornerRadius.l)
        .shadow(color: .black.opacity(Constants.Shadow.cardOpacity), radius: Constants.Shadow.cardRadius, x: 0, y: Constants.Shadow.cardY)
    }
    
    private func colorForIndex(_ index: Int) -> Color {
        let palette: [Color] = [.red, .teal, .purple, .yellow, .orange, .mint]
        return palette[index % palette.count]
    }
}

#Preview {
    AnalyticsView()
}


