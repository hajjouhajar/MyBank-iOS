import SwiftUI

@main
struct MyBankApp: App {
    @StateObject private var coordinator = AppCoordinator()

    var body: some Scene {
        WindowGroup {
            Group {
                if coordinator.isCheckingSession {
                    LoadingView(message: "Initialisation sécurisée...")
                } else if let user = coordinator.currentUser {
                    MainTabView(user: user)
                        .environmentObject(coordinator)
                } else {
                    LoginView { user in
                        coordinator.didLogin(user: user)
                    }
                }
            }
            .task {
                await coordinator.checkExistingSession()
            }
        }
    }
}

struct MainTabView: View {
    let user: User
    @EnvironmentObject private var coordinator: AppCoordinator

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {
            DashboardView(user: user)
                .tabItem {
                    Label("Accueil", systemImage: "house.fill")
                }
                .tag(AppTab.dashboard)

            AccountsListView()
                .tabItem {
                    Label("Comptes", systemImage: "creditcard.fill")
                }
                .tag(AppTab.accounts)

            TransactionsListView()
                .tabItem {
                    Label("Opérations", systemImage: "list.bullet.rectangle")
                }
                .tag(AppTab.transactions)

            TransferFormView()
                .tabItem {
                    Label("Virement", systemImage: "arrow.left.arrow.right.circle.fill")
                }
                .tag(AppTab.transfer)

            ProfileView(user: user)
                .tabItem {
                    Label("Profil", systemImage: "person.crop.circle.fill")
                }
                .tag(AppTab.profile)
        }
        .tint(AppColors.royalBlue)
    }
}
