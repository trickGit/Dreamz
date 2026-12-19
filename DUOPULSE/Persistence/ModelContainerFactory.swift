import Foundation
import SwiftData

enum ModelContainerFactory {
    static let schema = Schema([ActivityEntry.self])

    /// Store local usado pelo app.
    static func makeLocal() throws -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    /// Store em memória para previews e testes.
    static func makeInMemory() throws -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    /// Store em disco em um caminho explícito. Usado para validar reabertura do app nos testes.
    static func makeLocal(storeURL: URL) throws -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, url: storeURL)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
