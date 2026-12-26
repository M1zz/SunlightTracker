//
//  SunlightIntents.swift
//  SunlightTracker
//
//  "햇빛바라기, 오늘 햇빛 얼마나 받았어?" — 오늘 받은 햇빛과 목표까지 남은 시간을 알려 주고, 분을 돌려준다.
//  "햇빛바라기, 지금 밖에 나왔어" — 앱을 열고 햇빛 재기를 시작한다. 카메라로 밝기를 재야 해서 화면이 있어야 한다.
//  "햇빛바라기, 햇빛 30분 더해 줘" — 재지 못한 바깥 시간을 앱을 열지 않고 더한다(오늘 화면의 '직접 더하기'와 같다).
//  셋 다 앱과 같은 SunlightManager.shared 를 쓴다.
//

import AppIntents
import Foundation

struct TodaySunlightIntent: AppIntent {
    static let title = LocalizedStringResource("오늘 받은 햇빛", comment: "Siri: how much sunlight I got today")
    static let description = IntentDescription(
        LocalizedStringResource("오늘 받은 햇빛과 목표까지 남은 시간을 알려 줍니다.", comment: "Siri: today's sunlight description")
    )

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<Int> & ProvidesDialog {
        SunlightManager.shared.rollOverIfNewDay()
        let today = SunlightManager.shared.todayRecord
        let got = today.totalMinutes
        let goal = today.goalMinutes
        guard got > 0 else {
            return .result(value: 0, dialog: IntentDialog(LocalizedStringResource("오늘은 아직 햇빛을 받지 않았어요. 잠깐 나가 볼까요?", comment: "Siri: no sunlight yet today")))
        }
        guard got < goal else {
            return .result(value: got, dialog: IntentDialog(LocalizedStringResource("오늘 햇빛 \(got)분, 목표를 채웠어요.", comment: "Siri: goal reached. Argument is minutes")))
        }
        return .result(value: got, dialog: IntentDialog(LocalizedStringResource("오늘 햇빛 \(got)분 받았어요. 목표까지 \(goal - got)분 남았어요.", comment: "Siri: sunlight so far. Arguments: minutes, minutes left")))
    }
}

/// "지금 밖에 나왔어" — 앱을 열고 햇빛 재기를 시작한다. 처음 안내를 아직 안 봤으면 안내부터(카메라 물음이 안내 뒤에 있다).
struct GoOutsideIntent: AppIntent {
    static let title = LocalizedStringResource("햇빛 재기 시작", comment: "Siri: I just went outside — start measuring sunlight")
    static let description = IntentDescription(
        LocalizedStringResource("앱을 열고 햇빛 재기를 시작합니다. 카메라로 밝기를 재는 동안 앱을 켜 두세요.", comment: "Siri: start measuring description")
    )
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard UserDefaults.standard.bool(forKey: Onboarding.seenKey) else {
            return .result(dialog: IntentDialog(LocalizedStringResource("처음 안내를 마치면 햇빛을 잴 수 있어요.", comment: "Siri: finish onboarding first")))
        }
        SunlightManager.shared.startTracking()
        return .result(dialog: IntentDialog(LocalizedStringResource("햇빛을 재기 시작했어요. 밖에 있는 동안 앱을 켜 두세요.", comment: "Siri: started measuring sunlight")))
    }
}

/// "햇빛 30분 더해 줘" — 재지 못한 바깥 시간을 더한다. 오늘 화면의 직접 더하기와 같은 길(addManualSession).
struct AddSunlightIntent: AppIntent {
    static let title = LocalizedStringResource("햇빛 시간 더하기", comment: "Siri: add outdoor minutes that weren't measured")
    static let description = IntentDescription(
        LocalizedStringResource("재지 못한 바깥 시간을 오늘 햇빛에 더합니다.", comment: "Siri: add sunlight description")
    )

    @Parameter(title: LocalizedStringResource("분", comment: "Siri: minutes parameter"),
               description: LocalizedStringResource("밖에 있었던 시간(분)", comment: "Siri: minutes parameter description"),
               inclusiveRange: (1, 240),
               requestValueDialog: IntentDialog(LocalizedStringResource("밖에 몇 분 있었어요?", comment: "Siri: asks how many minutes outside")))
    var minutes: Int

    static var parameterSummary: some ParameterSummary {
        Summary("오늘 햇빛에 \(\.$minutes)분 더하기")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<Int> & ProvidesDialog {
        let manager = SunlightManager.shared
        manager.rollOverIfNewDay()
        manager.addManualSession(minutes: minutes)
        let total = manager.todayRecord.totalMinutes
        return .result(value: total, dialog: IntentDialog(LocalizedStringResource("\(minutes)분을 더했어요. 오늘 햇빛은 \(total)분이에요.", comment: "Siri: added minutes. Arguments: added minutes, today's total")))
    }
}

struct SunlightShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: TodaySunlightIntent(),
            phrases: ["How much sun have I had today in \(.applicationName)", "How much sunlight did I get in \(.applicationName)", "\(.applicationName) today"],
            shortTitle: "Today’s Sunlight",
            systemImageName: "sun.max"
        )
        AppShortcut(
            intent: GoOutsideIntent(),
            phrases: [
                "Start tracking my sunlight with \(.applicationName)",
                "I’m outside now in \(.applicationName)",
                "Start measuring sunlight in \(.applicationName)"
            ],
            shortTitle: LocalizedStringResource("햇빛 재기 시작", comment: "Siri: I just went outside — start measuring sunlight"),
            systemImageName: "figure.walk"
        )
        AppShortcut(
            intent: AddSunlightIntent(),
            phrases: [
                "Add my outdoor time to \(.applicationName)",
                "Add sunlight time in \(.applicationName)",
                "Log time outside in \(.applicationName)"
            ],
            shortTitle: LocalizedStringResource("햇빛 시간 더하기", comment: "Siri: add outdoor minutes that weren't measured"),
            systemImageName: "plus.circle"
        )
    }
}
