//
//  SettingsRow.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 17.11.2025.
//

import SwiftUI

struct SettingsRow<Trailing: View>: View {
    let icon: String
    let isImageAsset: Bool
    let title: String
    let action: () -> Void
    @ViewBuilder let trailing: Trailing
    
    init(
        icon: String,
        title: String,
        action: @escaping () -> Void,
        isImageAsset: Bool = false,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.icon = icon
        self.isImageAsset = isImageAsset
        self.title = title
        self.action = action
        self.trailing = trailing()
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Constants.Spacing.m) {
                Group {
                    if isImageAsset {
                        Image(icon)
                            .resizable()
                    } else {
                        Image(systemName: icon)
                    }
                }
                .font(.system(size: Constants.IconSize.m, weight: .medium))
                .foregroundColor(.spendlystIconGray)
                .frame(width: .buttonHeightXS, height: .buttonHeightXS)

                Text(title)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextPrimary)
                
                Spacer()
                
                if trailing is EmptyView {
                    Image(systemName: "chevron.right")
                        .font(.system(size: Constants.IconSize.xs, weight: .semibold))
                        .foregroundColor(.spendlystIconGray)
                } else {
                    trailing
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .padding(.horizontal, Constants.Padding.m)
            .padding(.vertical, Constants.Padding.m)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
