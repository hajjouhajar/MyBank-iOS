import SwiftUI

enum AppColors {
    static let emeraldDark = Color(red: 0.02, green: 0.31, blue: 0.23)   // #064E3B
    static let emerald = Color(red: 0.04, green: 0.41, blue: 0.28)       // #0A6847
    static let mintSoft = Color(red: 0.90, green: 0.96, blue: 0.93)      // #E6F4EE
    static let mintBackground = Color(red: 0.96, green: 0.97, blue: 0.96) // #F4F8F6
    static let border = Color(red: 0.90, green: 0.93, blue: 0.91)        // #E5ECE9

    // Semantic aliases used across views
    static let midnightBlue = emeraldDark
    static let royalBlue = emerald
    static let softBackground = mintBackground
    static let cardBackground = Color.white
    static let textPrimary = Color(red: 0.07, green: 0.09, blue: 0.15)
    static let textSecondary = Color(red: 0.42, green: 0.45, blue: 0.50)
    static let success = emerald
    static let danger = Color(red: 0.86, green: 0.15, blue: 0.15)
    static let warning = Color(red: 0.92, green: 0.58, blue: 0.10)
}

enum AppConstants {
    static let currencyCode = "MAD"
    static let keychainService = "com.mybank.demo.session"
    static let keychainSessionTokenKey = "session_token"
    static let keychainBiometricEnabledKey = "biometric_enabled"
    static let demoEmail = "demo@mybank.ma"
    static let demoPassword = "Password123!"
    static let apiBaseURL = "https://api.mybank.demo/v1"
}
