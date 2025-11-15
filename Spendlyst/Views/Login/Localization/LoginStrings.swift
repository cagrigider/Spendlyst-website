//
//  LoginStrings.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Foundation

enum LoginStrings: String {
    case appName = "Spendlyst"
    case welcomeBack = "Welcome back! Log in to continue tracking your spending."
    case emailAddress = "Email address"
    case emailPlaceholder = "Enter your email"
    case password = "Password"
    case passwordPlaceholder = "Enter your password"
    case forgotPassword = "Forgot Password?"
    case logIn = "Log In"
    case signUp = "Sign Up"
    case dontHaveAccount = "Don't have an account? "
    case orContinueWith = "or continue with"
    case appleSignIn = "Apple Sign-In"
    case googleSignIn = "Google Sign-In"
    
    var localized: String {
        NSLocalizedString(self.rawValue, comment: "")
    }
}

