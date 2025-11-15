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
            .padding(.bottom, 40)
            
            // Currency symbols
            VStack {
                HStack {
                    Text("$")
                        .font(.system(size: 40, weight: .light))
                        .foregroundColor(.white.opacity(0.7))
                        .offset(x: -60, y: -20)
                    
                    Spacer()
                    
                    Text("€")
                        .font(.system(size: 36, weight: .light))
                        .foregroundColor(.white.opacity(0.7))
                        .offset(x: 60, y: -30)
                }
                
                Spacer()
                
                Text("$")
                    .font(.system(size: 32, weight: .light))
                    .foregroundColor(.white.opacity(0.7))
                    .offset(x: 40, y: -40)
            }
        }
        .frame(height: 300)
        .cornerRadius(24)
        .padding(.horizontal, .spacingM)
    }
}

#Preview {
    OnboardingIllustrationView()
}

