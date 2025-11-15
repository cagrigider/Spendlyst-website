//
//  String+Localization.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 15.11.2025.
//

import Foundation

extension String {
    var localized: String {
        NSLocalizedString(self, comment: "")
    }
}

