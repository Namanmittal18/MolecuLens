import SwiftUI

struct ContentView: View {

    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false
    @StateObject private var exploreVM = ExploreViewModel()

    var body: some View {
        if hasSeenOnboarding {
            MainTabView(exploreVM: exploreVM)
        } else {
            OnboardingView(hasSeenOnboarding: $hasSeenOnboarding)
        }
    }
}

struct MainTabView: View {

    @ObservedObject var exploreVM: ExploreViewModel
    
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ExploreView(viewModel: exploreVM)
                .tabItem { Label("Visualise", systemImage: "sparkles") }
                .tag(0)

            DiscoverView(exploreVM: exploreVM, selectedTab: $selectedTab)
                .tabItem { Label("Discover", systemImage: "books.vertical.fill") }
                .tag(1)

        }
        .tint(.cyan)
    }
}
