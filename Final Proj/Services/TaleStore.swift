import FirebaseFirestore
import Observation
import UIKit

@Observable
final class TaleStore {
    var tales: [Tale] = []
    var errorMessage: String?
    var isLoading = true

    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?

    func startListening(for uid: String) {
        listener?.remove()
        listener = db.collection("tales")
            .whereField("createdBy", isEqualTo: uid)
            .addSnapshotListener { [weak self] snapshot, error in
                self?.isLoading = false
                if let error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                self?.tales = snapshot?.documents.compactMap {
                    try? $0.data(as: Tale.self)
                }.sorted { $0.createdAt > $1.createdAt } ?? []
            }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    @discardableResult
    func save(_ tale: Tale) async -> String? {
        do {
            if let id = tale.id {
                try db.collection("tales").document(id).setData(from: tale, merge: true)
                return id
            } else {
                let ref = try db.collection("tales").addDocument(from: tale)
                return ref.documentID
            }
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    func delete(_ tale: Tale) {
        guard let id = tale.id else { return }
        db.collection("tales").document(id).delete { [weak self] error in
            if let error {
                self?.errorMessage = error.localizedDescription
            }
        }
    }

    /// Downscales and re-compresses an illustration so a whole Tale document
    /// (4-5 chapter images plus text) comfortably stays under Firestore's 1MB cap.
    static func compressForStorage(_ data: Data) -> Data {
        guard let image = UIImage(data: data) else { return data }
        let maxDimension: CGFloat = 360
        let scale = min(1, maxDimension / max(image.size.width, image.size.height))
        let targetSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)

        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        return resized.jpegData(compressionQuality: 0.6) ?? data
    }
}
