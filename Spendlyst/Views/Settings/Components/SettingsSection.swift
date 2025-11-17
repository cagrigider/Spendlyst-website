//
//  SettingsSection.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import SwiftUI

struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.spendlystTextSecondary)
                .textCase(.uppercase)
                .padding(.horizontal, Constants.Padding.s)
            
            VStack(spacing: 0) {
                content
            }
            .background(Color.spendlystCardBackground)
            .cornerRadius(Constants.CornerRadius.m)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.CornerRadius.m)
                    .stroke(Color.spendlystDivider, lineWidth: 1)
            )
        }
    }
}

