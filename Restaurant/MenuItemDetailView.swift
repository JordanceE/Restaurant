import SwiftUI
import MapKit
import Combine

struct MenuItemDetailView: View {
    let item: MenuItem

    @EnvironmentObject var store: MenuStore
    @StateObject private var downloader = WebDownloader()
    @StateObject private var locationManager = LocationManager()

    @State private var commentText: String = ""
    @State private var showCamera = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                // Основна слика (од Assets)
                Image(item.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 200)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                // Прикачена слика (од камера)
                if let filename = store.note(for: item).attachedImageFilename,
                   let uiImage = LocalImageStorage.loadImage(filename: filename) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 220)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    Text("Прикачена слика ✅")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Button {
                    showCamera = true
                } label: {
                    Label("Сликај и прикачи слика", systemImage: "camera.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

                // Коментар
                VStack(alignment: .leading, spacing: 8 ) {
                    Text("Коментар")
                        .font(.headline)
                    TextField("Напиши коментар...", text: $commentText, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(3...6)

                    Button("Зачувај коментар") {
                        store.addComment(commentText, for: item)
                        commentText = ""
                    }
                    .buttonStyle(.bordered)
                }
                let note = store.note(for: item)

                if !note.comments.isEmpty {
                    VStack(alignment: .leading, spacing: 8 ) {
                        Text("Коментари").font(.headline)
                        ForEach(note.comments) { c in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(c.text)
                                Text(c.createdAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(10)
                            .background(Color.secondary.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }

                // Web download
                VStack(alignment: .leading, spacing: 8 ) {
                    Text("Веб сервис")
                        .font(.headline)

                    Text("Статус: \(downloader.status)")
                        .foregroundStyle(.secondary)

                    if let size = downloader.lastSizeBytes {
                        Text("Големина: \(size) bytes")
                            .foregroundStyle(.secondary)
                    }

                    Button("Симни онлајн ресурс") {
                        Task { await downloader.downloadSampleResource() }
                    }
                    .buttonStyle(.bordered)
                }

                // Мапа + локација
                VStack(alignment: .leading, spacing: 8 ) {
                    Text("Локација")
                        .font(.headline)

                    Button("Дозволи локација") {
                        locationManager.requestPermission()
                    }
                    .buttonStyle(.bordered)

                    Map {
                        Marker("Ресторан", coordinate: restaurantCoordinate)

                        if let user = locationManager.userLocation {
                            Marker("Ти", coordinate: user)
                        }
                    }
                    .frame(height: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    Text("Ресторан: замислена локација (пример).")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // вчитај existing comment во state
            locationManager.startUpdates()
        }
        .sheet(isPresented: $showCamera) {
            CameraPicker { image in
                do {
                    let filename = try LocalImageStorage.saveJPEG(image)
                    store.setAttachedImageFilename(filename, for: item)
                } catch {
                    // нема краш — само нема да зачува
                }
            }
        }
    }
}
