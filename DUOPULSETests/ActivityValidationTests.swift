import XCTest
@testable import DUOPULSE

final class ActivityValidationTests: XCTestCase {
    private let now = Date()

    func testStrengthRequiresAtLeastOneMuscleGroup() {
        let draft = ActivityDraft(
            kind: .strength,
            performedAt: now.addingTimeInterval(-3_600),
            durationMinutes: 40,
            muscleGroups: []
        )

        XCTAssertTrue(draft.validationErrors(now: now).contains("Selecione ao menos um grupo muscular."))
    }

    func testCardioRequiresModality() {
        let draft = ActivityDraft(
            kind: .cardio,
            performedAt: now.addingTimeInterval(-3_600),
            durationMinutes: 30,
            cardioType: nil
        )

        XCTAssertTrue(draft.validationErrors(now: now).contains("Selecione a modalidade de cardio."))
    }

    func testFutureDateIsBlocked() {
        let draft = ActivityDraft(
            kind: .cardio,
            performedAt: now.addingTimeInterval(3_600),
            durationMinutes: 30,
            cardioType: .running
        )

        XCTAssertTrue(draft.validationErrors(now: now).contains("Não é possível registrar uma atividade com data futura."))
    }

    func testDurationMustBePositive() {
        let draft = ActivityDraft(
            kind: .strength,
            performedAt: now.addingTimeInterval(-3_600),
            durationMinutes: 0,
            muscleGroups: [.chest]
        )

        XCTAssertTrue(draft.validationErrors(now: now).contains("Informe uma duração maior que zero."))
    }

    func testNegativeDistanceIsBlocked() {
        let draft = ActivityDraft(
            kind: .cardio,
            performedAt: now.addingTimeInterval(-3_600),
            durationMinutes: 30,
            cardioType: .walking,
            distanceKm: -1
        )

        XCTAssertTrue(draft.validationErrors(now: now).contains("Informe uma distância válida (maior ou igual a zero)."))
    }

    func testOptionalFieldsDoNotBlockSaving() {
        let strength = ActivityDraft(
            kind: .strength,
            performedAt: now.addingTimeInterval(-86_400),
            durationMinutes: 30,
            notes: "   ",
            muscleGroups: [.legs]
        )
        let cardio = ActivityDraft(
            kind: .cardio,
            performedAt: now.addingTimeInterval(-86_400),
            durationMinutes: 25,
            cardioType: .elliptical,
            distanceKm: nil
        )

        XCTAssertTrue(strength.validationErrors(now: now).isEmpty)
        XCTAssertTrue(cardio.validationErrors(now: now).isEmpty)
        XCTAssertNil(strength.normalizedNotes)
    }

    func testValidationMessagesFollowSelectedLanguage() {
        let draft = ActivityDraft(
            kind: .strength,
            performedAt: now.addingTimeInterval(3_600),
            durationMinutes: 0,
            muscleGroups: []
        )

        XCTAssertEqual(
            draft.validationErrors(now: now, language: .ptBR),
            [
                "Informe uma duração maior que zero.",
                "Não é possível registrar uma atividade com data futura.",
                "Selecione ao menos um grupo muscular."
            ]
        )

        let english = draft.validationErrors(now: now, language: .en)
        XCTAssertTrue(english.contains("Enter a duration greater than zero."))
        XCTAssertTrue(english.contains("Future dates can't be used for an activity."))
        XCTAssertTrue(english.contains("Select at least one muscle group."))

        let korean = draft.validationErrors(now: now, language: .ko)
        XCTAssertTrue(korean.contains("운동 시간은 0보다 커야 합니다."))
        XCTAssertTrue(korean.contains("미래 날짜로는 활동을 등록할 수 없습니다."))
        XCTAssertTrue(korean.contains("근육 부위를 하나 이상 선택해 주세요."))
    }
}
