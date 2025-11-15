//
//  AuthenticationStrings.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Foundation

enum AuthenticationStrings: String {
    case appName = "Spendlyst"
    case subtitle = "Create your account to start tracking smarter."
    case continueWithApple = "Continue with Apple"
    case continueWithGoogle = "Continue with Google"
    case continueWithEmail = "Continue with Email"
    case logInInstead = "Log In Instead"
    case continueAsGuest = "Continue as Guest"
    case dividerOr = "or"
    case privacyNote = "By continuing, you agree to Spendlyst's Terms & Privacy Policy."
    case terms = "Terms"
    case privacyPolicy = "Privacy Policy"
    
    var localized: String {
        NSLocalizedString(self.rawValue, comment: "")
    }
}

