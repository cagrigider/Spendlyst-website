//
//  OnboardingIllustrationView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct OnboardingIllustrationView: View {
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.spendlystAccent.opacity(0.8), Color.spendlystSecondary.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Chart bars illustration
            HStack(spacing: 16) {
                ForEach([0.6, 0.9, 0.7, 0.8], id: \.self) { height in
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 40, height: height * 120)
                }
            }

            moneyIcons
        }
        .frame(height: 300)
        .cornerRadius(24)
        .padding(.horizontal, .spacingM)
    }

    private var moneyIcons: some View {
        // Currency symbols - different countries
        VStack {
            // Top row of currency symbols
            HStack {
                // Dollar sign - USD
                CurrencySymbol(text: "$", size: 38)

                Spacer()

                // Japanese Yen/Yuan - JPY/CNY
                CurrencySymbol(text: "¥", size: 38)

                Spacer()

                // Korean Won - KRW
                CurrencySymbol(text: "₩", size: 38)

                Spacer()

                // Euro sign - EUR
                CurrencySymbol(text: "€", size: 38)
            }
            .padding(.horizontal, Constants.Padding.l)
            .padding(.top, Constants.Padding.m)

            Spacer()

            // Bottom row of currency symbols
            HStack {
                // British Pound - GBP
                CurrencySymbol(text: "£", size: 38)

                Spacer()

                // Thai Baht - THB
                CurrencySymbol(text: "฿", size: 38)

                Spacer()

                // Russian Ruble - RUB
                CurrencySymbol(text: "₽", size: 38)

                Spacer()

                // Turkish Lira - TRY
                CurrencySymbol(text: "₺", size: 38)
            }
            .padding(.horizontal, Constants.Padding.l)
            .padding(.bottom, Constants.Padding.m)
        }
    }
}

// MARK: - Helper Views

private struct CurrencySymbol: View {
    let text: String
    let size: CGFloat
    
    var body: some View {
        if !text.isEmpty {
            Text(text)
                .font(.system(size: size, weight: .light))
                .foregroundColor(.white.opacity(0.75))
        } else {
            Color.clear
                .frame(width: size, height: size)
        }
    }
}

#Preview {
    OnboardingIllustrationView()
}

