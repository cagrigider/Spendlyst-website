//
//  TextFieldView.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import SwiftUI

struct TextFieldView: View {
    let title: String
    let placeholder: String
    let icon: String
    @Binding var text: String
    var isSecure: Bool = false
    var showToggle: Bool = false
    var showPassword: Binding<Bool>? = nil
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .never
    
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Spacing.s) {
            Text(title)
                .font(.spendlystSubheadline)
                .foregroundColor(.spendlystTextPrimary)
            
            HStack(spacing: Constants.Spacing.m) {
                Image(systemName: icon)
                    .font(.system(size: Constants.IconSize.m, weight: .regular))
                    .foregroundColor(.spendlystTextSecondary)
                    .frame(width: Constants.IconSize.m)
                
                Group {
                    if isSecure, let showPasswordBinding = showPassword {
                        if showPasswordBinding.wrappedValue {
                            TextField("", text: $text)
                                .textInputAutocapitalization(autocapitalization)
                                .autocorrectionDisabled()
                                .keyboardType(keyboardType)
                                .foregroundColor(.spendlystTextPrimary)
                                .tint(.spendlystPrimary)
                                .placeholder(placeholder, show: text.isEmpty)
                        } else {
                            SecureField("", text: $text)
                                .textInputAutocapitalization(autocapitalization)
                                .autocorrectionDisabled()
                                .keyboardType(keyboardType)
                                .foregroundColor(.spendlystTextPrimary) // ensures dots visible in dark mode
                                .tint(.spendlystPrimary)
                                .placeholder(placeholder, show: text.isEmpty)
                        }
                    } else {
                        TextField("", text: $text)
                            .textInputAutocapitalization(autocapitalization)
                            .autocorrectionDisabled()
                            .keyboardType(keyboardType)
                            .foregroundColor(.spendlystTextPrimary)
                            .tint(.spendlystPrimary)
                            .placeholder(placeholder, show: text.isEmpty)
                    }
                }
                
                if showToggle, let showPasswordBinding = showPassword {
                    Button(action: {
                        showPasswordBinding.wrappedValue.toggle()
                    }) {
                        Image(systemName: showPasswordBinding.wrappedValue ? "eye.slash.fill" : "eye.fill")
                            .font(.system(size: Constants.IconSize.s, weight: .regular))
                            .foregroundColor(.spendlystTextSecondary)
                    }
                }
            }
            .padding(.horizontal, Constants.Padding.m)
            .frame(height: Constants.ButtonHeight.large)
            .background(Color.spendlystCardBackground)
            .cornerRadius(Constants.CornerRadius.s)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.CornerRadius.s)
                    .stroke(Color.spendlystDivider, lineWidth: 1)
            )
        }
    }
}

#if canImport(SwiftUI)
// MARK: - Placeholder overlay to ensure readable placeholders in dark mode
private extension View {
    func placeholder(_ text: String, show: Bool, alignment: Alignment = .leading) -> some View {
        overlay(alignment: alignment) {
            if show {
                Text(text)
                    .font(.spendlystBody)
                    .foregroundColor(.spendlystTextSecondary)
            }
        }
    }
}
#endif
#Preview {
    VStack(spacing: Constants.Spacing.l) {
        TextFieldView(
            title: "login.field.email".localized,
            placeholder: "login.field.emailPlaceholder".localized,
            icon: "envelope.fill",
            text: .constant("")
        )
        
        TextFieldView(
            title: "login.field.password".localized,
            placeholder: "login.field.passwordPlaceholder".localized,
            icon: "lock.fill",
            text: .constant(""),
            isSecure: true,
            showToggle: true,
            showPassword: .constant(false)
        )
    }
    .padding()
}

