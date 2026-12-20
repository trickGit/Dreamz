import SwiftData
import XCTest
@testable import DUOPULSE

final class ActivityPersistenceTests: XCTestCase {
    func testOptionalFieldsAndPastDateSurviveSave() throws {
        let container = try ModelContainerFactory.makeInMemory()
        let context = ModelContext(container)
        let past = Date().addingTimeInterval(-172_800)

        let draft = ActivityDraft(
            kind: .cardio,
            performedAt: past,
            durationMinutes: 32,
            intensity: .light,
            notes: "  ",
            cardioType: .cycling,
            distanceKm: nil
        )
        context.insert(ActivityEntry(draft: draft))
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<ActivityEntry>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.kind, .cardio)
        XCTAssertEqual(fetched.first?.cardioType, .cycling)
        XCTAssertEqual(fetched.first?.durationMinutes, 32)
        XCTAssertNil(fetched.first?.distanceKm)
        XCTAssertNil(fetched.first?.notes)
        XCTAssertEqual(
            fetched.first?.performedAt.timeIntervalSinceReferenceDate ?? 0,
            past.timeIntervalSinceReferenceDate,
            accuracy: 0.001
        )
    }

    func testStrengthStoresMultipleMuscleGroups() throws {
        let container = try ModelContainerFactory.makeInMemory()
        let context = ModelContext(container)

        let draft = ActivityDraft(
            kind: .strength,
            performedAt: Date().addingTimeInterval(-3_600),
            durationMinutes: 50,
            muscleGroups: [.chest, .triceps]
        )
        context.insert(ActivityEntry(draft: draft))
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<ActivityEntry>())
        XCTAssertEqual(Set(fetched.first?.muscleGroups ?? []), Set([.chest, .triceps]))
        XCTAssertNil(fetched.first?.cardioType)
        XCTAssertNil(fetched.first?.distanceKm)
    }

    func testEditingUpdatesValuesAndUpdatedAt() throws {
        let container = try ModelContainerFactory.makeInMemory()
        let context = ModelContext(container)
        let past = Date().addingTimeInterval(-86_400)

        let entry = ActivityEntry(
            kind: .strength,
            performedAt: past,
            durationMinutes: 20,
            muscleGroups: [.chest]
        )
        context.insert(entry)
        try context.save()
        let originalUpdatedAt = entry.updatedAt

        let edited = ActivityDraft(
            kind: .strength,
            performedAt: past,
            durationMinutes: 45,
            intensity: .intense,
            notes: "  treino bom  ",
            muscleGroups: [.legs, .back]
        )
        entry.apply(edited, now: Date().addingTimeInterval(1))
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<ActivityEntry>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.durationMinutes, 45)
        XCTAssertEqual(fetched.first?.intensity, .intense)
        XCTAssertEqual(fetched.first?.notes, "treino bom")
        XCTAssertEqual(Set(fetched.first?.muscleGroups ?? []), Set([.legs, .back]))
        XCTAssertGreaterThan(fetched.first?.updatedAt ?? .distantPast, originalUpdatedAt)
    }

    func testDeleteRemovesEntryFromStore() throws {
        let container = try ModelContainerFactory.makeInMemory()
        let context = ModelContext(container)

        let entry = ActivityEntry(
            kind: .cardio,
            performedAt: Date().addingTimeInterval(-3_600),
            durationMinutes: 15,
            cardioType: .walking
        )
        context.insert(entry)
        try context.save()
        XCTAssertEqual(try context.fetch(FetchDescriptor<ActivityEntry>()).count, 1)

        context.delete(entry)
        try context.save()

        XCTAssertTrue(try context.fetch(FetchDescriptor<ActivityEntry>()).isEmpty)
    }

    func testEntryPersistsAfterReopeningStore() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("DUOPULSETests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let storeURL = directory.appendingPathComponent("store.model")
        let past = Date().addingTimeInterval(-259_200)

        do {
            let container = try ModelContainerFactory.makeLocal(storeURL: storeURL)
            let context = ModelContext(container)
            let draft = ActivityDraft(
                kind: .strength,
                performedAt: past,
                durationMinutes: 60,
                muscleGroups: [.shoulders]
            )
            context.insert(ActivityEntry(draft: draft))
            try context.save()
        }

        let reopened = try ModelContainerFactory.makeLocal(storeURL: storeURL)
        let fetched = try ModelContext(reopened).fetch(FetchDescriptor<ActivityEntry>())

        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.summaryTitle, "Ombros")
        XCTAssertEqual(fetched.first?.durationMinutes, 60)
        XCTAssertEqual(
            fetched.first?.performedAt.timeIntervalSinceReferenceDate ?? 0,
            past.timeIntervalSinceReferenceDate,
            accuracy: 0.001
        )
    }

    func testDetailSnapshotKeepsValuesAfterDeletion() throws {
        let container = try ModelContainerFactory.makeInMemory()
        let context = ModelContext(container)
        let past = Date().addingTimeInterval(-3_600)

        let entry = ActivityEntry(
            kind: .cardio,
            performedAt: past,
            durationMinutes: 30,
            intensity: .intense,
            notes: "corrida leve",
            cardioType: .running,
            distanceKm: 5.5
        )
        context.insert(entry)
        try context.save()

        let snapshot = ActivityEntrySnapshot(entry: entry)
        context.delete(entry)
        try context.save()

        XCTAssertTrue(try context.fetch(FetchDescriptor<ActivityEntry>()).isEmpty)
        XCTAssertEqual(snapshot.kind, .cardio)
        XCTAssertEqual(snapshot.durationMinutes, 30)
        XCTAssertEqual(snapshot.intensity, .intense)
        XCTAssertEqual(snapshot.cardioType, .running)
        XCTAssertEqual(snapshot.distanceKm, 5.5)
        XCTAssertEqual(snapshot.notes, "corrida leve")
        XCTAssertEqual(snapshot.summaryTitle, "Corrida")
        XCTAssertEqual(
            snapshot.performedAt.timeIntervalSinceReferenceDate,
            past.timeIntervalSinceReferenceDate,
            accuracy: 0.001
        )
    }

    func testApplyingDraftWithAnotherKindNormalizesTypeSpecificFields() throws {
        let container = try ModelContainerFactory.makeInMemory()
        let context = ModelContext(container)
        let past = Date().addingTimeInterval(-86_400)

        let entry = ActivityEntry(
            kind: .strength,
            performedAt: past,
            durationMinutes: 40,
            muscleGroups: [.chest, .triceps]
        )
        context.insert(entry)
        try context.save()

        // A V1 não oferece troca de tipo na interface (o formulário mantém o tipo),
        // mas o método do modelo normaliza os campos se receber outro tipo.
        let cardioDraft = ActivityDraft(
            kind: .cardio,
            performedAt: past,
            durationMinutes: 35,
            intensity: .normal,
            notes: "mudou para cardio",
            muscleGroups: [.legs],
            cardioType: .cycling,
            distanceKm: 12
        )
        entry.apply(cardioDraft, now: Date().addingTimeInterval(1))
        try context.save()

        var fetched = try context.fetch(FetchDescriptor<ActivityEntry>())
        XCTAssertEqual(fetched.first?.kind, .cardio)
        XCTAssertTrue(
            fetched.first?.muscleGroups.isEmpty ?? false,
            "Campos de força devem ser limpos ao virar cardio."
        )
        XCTAssertEqual(fetched.first?.cardioType, .cycling)
        XCTAssertEqual(fetched.first?.distanceKm, 12)

        let strengthDraft = ActivityDraft(
            kind: .strength,
            performedAt: past,
            durationMinutes: 50,
            intensity: .intense,
            muscleGroups: [.back],
            cardioType: .running,
            distanceKm: 8
        )
        fetched.first?.apply(strengthDraft, now: Date().addingTimeInterval(2))
        try context.save()

        fetched = try context.fetch(FetchDescriptor<ActivityEntry>())
        XCTAssertEqual(fetched.first?.kind, .strength)
        XCTAssertEqual(fetched.first?.muscleGroups, [.back])
        XCTAssertNil(fetched.first?.cardioType, "Campos de cardio devem ser limpos ao virar força.")
        XCTAssertNil(fetched.first?.distanceKm)
    }

    func testLocalizationDoesNotChangeStoredRawValuesOrNotes() throws {
        let container = try ModelContainerFactory.makeInMemory()
        let context = ModelContext(container)
        let past = Date().addingTimeInterval(-3_600)
        let notes = "Treino forte\ncom foco"

        let entry = ActivityEntry(
            kind: .strength,
            performedAt: past,
            durationMinutes: 45,
            intensity: .intense,
            notes: notes,
            muscleGroups: [.chest, .legs]
        )
        context.insert(entry)
        try context.save()

        let fetched = try XCTUnwrap(try context.fetch(FetchDescriptor<ActivityEntry>()).first)
        XCTAssertEqual(fetched.summaryTitle(in: .ptBR), "Peito, Pernas")
        XCTAssertEqual(fetched.summaryTitle(in: .en), "Chest, Legs")
        XCTAssertEqual(fetched.summaryTitle(in: .ko), "가슴, 다리")

        XCTAssertEqual(fetched.notes, notes)
        XCTAssertEqual(fetched.kindRaw, "strength")
        XCTAssertEqual(fetched.intensityRaw, "intense")
        XCTAssertEqual(fetched.muscleGroupRaws, ["chest", "legs"])

        let snapshot = ActivityEntrySnapshot(entry: fetched)
        XCTAssertEqual(snapshot.summaryTitle(in: .en), "Chest, Legs")
        XCTAssertEqual(snapshot.notes, notes)
    }
}
