import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            NewTaleView()
                .tabItem { Label("New Tale", systemImage: "wand.and.stars") }

            MyTalesView()
                .tabItem { Label("My Tales", systemImage: "books.vertical") }
        }
    }
}

#Preview {
    MainTabView()
        .environment(AuthViewModel())
}
