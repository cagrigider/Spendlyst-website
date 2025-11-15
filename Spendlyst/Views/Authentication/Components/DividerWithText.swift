//
//  DividerWithText.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct DividerWithText: View {
    let text: LocalizedStringKey
    
    var body: some View {
        HStack(spacing: Constants.Spacing.m) {
            Rectangle()
                .fill(Color.spendlystDivider)
                .frame(height: 1)
            
            Text(text)
                .font(.spendlystCaption)
                .foregroundColor(.spendlystTextSecondary)
            
            Rectangle()
                .fill(Color.spendlystDivider)
                .frame(height: 1)
        }
        .padding(.horizontal, Constants.Padding.l)
    }
}

#Preview {
    DividerWithText(text: LocalizedStringKey(AuthenticationStrings.dividerOr.rawValue))
}

