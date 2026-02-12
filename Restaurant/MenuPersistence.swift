import Foundation
import UIKit
import Combine

struct MenuItem: Identifiable, Hashable, Codable {
    let id: UUID
    let title: String
    let subtitle: String
    let imageName: String // од Assets (pizza, burger...)
}

struct CommentEntry: Codable, Hashable, Identifiable {
    let id: UUID
    let text: String
    let createdAt: Date
}

struct MenuItemNote: Codable, Hashable {
    var comments: [CommentEntry]
    var attachedImageFilename: String?
}
final class MenuStore: ObservableObject {
    @Published var notes: [UUID: MenuItemNote] = [:] {
        didSet { save() }
    }

    private let storageKey = "menu_item_notes_v1"

    init() {
        load()
    }

    func note(for item: MenuItem) -> MenuItemNote {
        notes[item.id] ?? MenuItemNote(comments: [], attachedImageFilename: nil)
    }
    
    func addComment(_ text: String, for item: MenuItem) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        var n = note(for: item)
        n.comments.append(CommentEntry(id: UUID(), text: trimmed, createdAt: Date()))
        notes[item.id] = n
    }

    func setAttachedImageFilename(_ filename: String?, for item: MenuItem) {
        var n = note(for: item)
        n.attachedImageFilename = filename
        notes[item.id] = n
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        do {
            notes = try JSONDecoder().decode([UUID: MenuItemNote].self, from: data)
        } catch {
            notes = [:]
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(notes)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            // ако не успее, нема да крашне — само нема да запамти
        }
    }
}

// MARK: - Image saving / loading

enum LocalImageStorage {
    static func documentsURL() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static func saveJPEG(_ image: UIImage, quality: CGFloat = 0.85) throws -> String {
        let filename = "menu_attach_\(UUID().uuidString).jpg"
        let url = documentsURL().appendingPathComponent(filename)
        guard let data = image.jpegData(compressionQuality: quality) else {
            throw NSError(domain: "jpeg", code: -1)
        }
        try data.write(to: url, options: .atomic)
        return filename
    }

    static func loadImage(filename: String) -> UIImage? {
        let url = documentsURL().appendingPathComponent(filename)
        return UIImage(contentsOfFile: url.path)
    }
}
