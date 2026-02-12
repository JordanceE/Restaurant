import Foundation
import Combine

@MainActor
final class WebDownloader: ObservableObject {
    @Published var status: String = "Не е симнато"
    @Published var lastSizeBytes: Int?

    func downloadSampleResource() async {
        // Пример јавен ресурс (JSON)
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/todos/1") else { return }

        do {
            status = "Симнувам..."
            let (data, _) = try await URLSession.shared.data(from: url)
            lastSizeBytes = data.count
            status = "Симнато ✅"
        } catch {
            status = "Грешка при симнување ❌"
        }
    }
}
