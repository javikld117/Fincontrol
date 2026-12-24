import SwiftUI

@main
struct FinControlApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.light)
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        Group {
            if store.isAuthenticated {
                MainView()
            } else {
                LoginView()
            }
        }
        .task { await store.restoreSession() }
    }
}
