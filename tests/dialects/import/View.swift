import SwiftUI

// widok
struct RootView: View {
    @Environment(\.dismiss) private var dismiss
    let items: [String]
    var body: some View {
        List(items, id: \.self) { item in
            Button(action: { dismiss() }) { Text(item) }
        }
    }
    func pick(_ i: Int) -> String? {
        guard i >= 0 && i < items.count else { return nil }
        return items[i]
    }
}
