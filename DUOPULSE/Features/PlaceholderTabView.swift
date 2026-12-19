import SwiftUI

struct PlaceholderTabView: View {
    let title: String
    let symbol: String

    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label(title, systemImage: symbol)
            } description: {
                Text("Esta área ainda não foi implementada. Ela ficará disponível em um próximo incremento.")
            }
            .navigationTitle(title)
        }
    }
}
