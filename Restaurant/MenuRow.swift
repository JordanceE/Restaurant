import SwiftUI

struct MenuRow: View {
    let item: MenuItem
    @EnvironmentObject var store: MenuStore

    var body: some View {
        let note = store.note(for: item)

        HStack(spacing: 12) {
            Image(item.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title).font(.headline)
                Text(item.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if !note.comments.isEmpty {
                    Text("💬 Има коментар")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            if note.attachedImageFilename != nil {
                Image(systemName: "paperclip")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}
