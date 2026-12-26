import SwiftUI

enum AppTab: Hashable {
    case dashboard
    case accounts
    case transactions
    case transfer
    case profile
}

@MainActor
final class AppCoordinator: ObservableObject {
    @Published var currentUser: User?
    @Published var selectedTab: AppTab = .dashboard
    @Published var isCheckingSession: Bool = true

    private let authService: AuthenticationServiceProtocol

    init(authService: AuthenticationServiceProtocol = AuthenticationService()) {
        self.authService = authService
    }

    func checkExistingSession() async {
        isCheckingSession = true
        defer { isCheckingSession = false }

        do {
            currentUser = try await authService.restoreSession()
        } catch {
            currentUser = nil
        }
    }

    func didLogin(user: User) {
        withAnimation(.easeInOut(duration: 0.25)) {
            currentUser = user
            selectedTab = .dashboard
        }
    }

    func logout() {
        try? authService.logout()
        withAnimation(.easeInOut(duration: 0.25)) {
            currentUser = nil
        }
    }
}
