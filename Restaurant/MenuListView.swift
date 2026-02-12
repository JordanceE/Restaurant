import SwiftUI

struct MenuListView: View {
    let title: String
    let items: [MenuItem]

    var body: some View {
        NavigationStack {
            List(items) { item in
                NavigationLink {
                    MenuItemDetailView(item: item)
                } label: {
                    MenuRow(item: item)
                }
            }
            .navigationTitle(title)
            .listStyle(.insetGrouped)
        }
    }
}
