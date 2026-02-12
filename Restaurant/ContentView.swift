import SwiftUI

struct ContentView: View {
    @StateObject private var store = MenuStore()

    var body: some View {
        TabView {
            MenuListView(title: "Пијалоци", items: SampleData.drinks)
                .tabItem { Label("Пијалоци", systemImage: "cup.and.saucer.fill") }

            MenuListView(title: "Храна", items: SampleData.food)
                .tabItem { Label("Храна", systemImage: "fork.knife") }
        }
        .environmentObject(store)
    }
}
