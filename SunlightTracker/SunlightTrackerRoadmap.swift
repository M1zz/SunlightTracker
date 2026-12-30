//
//  SunlightTrackerRoadmap.swift
//  SunlightTracker
//
//  **앞으로 만들 것**의 원본. 설정 ▸ 지원 ▸ 앞으로 만들 기능(`LeeoRoadmapView`)이 이 목록을 그대로 보여 준다.
//
//  ⚠️ 개발하다 "이건 다음에" 가 생기면 **여기에 한 줄을 더한다.** 코드의 TODO 주석으로만 남기지 않는다.
//     - 새 항목: `.planned`. 손대기 시작하면 `.building`. 내보내면 `.shipped("1.2.0")`.
//     - id 는 한 번 정하면 바꾸지 않는다(문구는 바꿔도 된다). 같은 피처는 다른 앱과 같은 id 를 쓴다.
//     - 문구는 사용자 말로 쓴다(내부 이름 · 기술 용어 금지). 키가 한국어 화면 문구이고, 다른 언어는 Localizable.xcstrings 에 채운다.
//     - 사용자에게 보일 만한 것만 적는다. 리팩터링 · 시험 · 빌드 설정은 `.sprintcommander/tasks.json` 의 몫이다.
//

import SwiftUI
import LeeoKit

extension SunlightTrackerSpec {
    static var roadmap: [LeeoRoadmapItem] {[
        // MARK: 1.1.0 에 나간 것
        .init(id: "health.daylight", status: .shipped("1.1.0"),
              title: NSLocalizedString("Apple Watch 햇빛 시간 받기", comment: "Roadmap item: daylight time from Apple Watch via Health"),
              detail: NSLocalizedString("Apple Watch가 잰 햇빛 시간으로, 앱을 켜 두지 않아도 햇빛 배터리가 차요.", comment: "Roadmap item detail: daylight time from Apple Watch via Health")),
        .init(id: "watch", status: .shipped("1.1.0"),
              title: NSLocalizedString("Apple Watch에서 햇빛 배터리 보기", comment: "Roadmap item: Apple Watch app and complication"),
              detail: NSLocalizedString("손목을 들면 햇빛 배터리와 오늘 받은 햇빛이 보여요.", comment: "Roadmap item detail: Apple Watch app and complication")),

        // MARK: 1.2.0 에 나간 것
        .init(id: "battery.single", status: .shipped("1.2.0"),
              title: NSLocalizedString("햇빛 배터리 하나로", comment: "Roadmap item: one sunlight battery filled by time outside, shown as a sun gauge"),
              detail: NSLocalizedString("밖에 있던 시간만큼 바로 차고, 첫 화면에서 얼마나 남았는지 보여요.", comment: "Roadmap item detail: one sunlight battery filled by time outside")),

        // MARK: 다음에 만들어요
        .init(id: "a11y.voiceover", status: .shipped("1.1.0"),
              title: NSLocalizedString("VoiceOver로 더 편하게", comment: "Roadmap item: better VoiceOver support"),
              detail: NSLocalizedString("화면 읽기 기능이 단추와 햇빛 기록을 빠짐없이, 알맞은 순서로 읽어 줘요.", comment: "Roadmap item detail: better VoiceOver support")),
        .init(id: "a11y.largetext", status: .shipped("1.1.0"),
              title: NSLocalizedString("큰 글씨에 맞춘 화면", comment: "Roadmap item: Dynamic Type layouts"),
              detail: NSLocalizedString("글자 크기를 키워도 잘리지 않고 보기 좋게 다시 배치돼요.", comment: "Roadmap item detail: Dynamic Type layouts")),
        .init(id: "a11y.contrast", status: .shipped("1.1.0"),
              title: NSLocalizedString("보기 편한 색과 대비", comment: "Roadmap item: contrast and color"),
              detail: NSLocalizedString("대비를 높이거나 색을 구별하기 어려워도 내용을 알아볼 수 있어요.", comment: "Roadmap item detail: contrast and color")),
        .init(id: "a11y.motion", status: .shipped("1.1.0"),
              title: NSLocalizedString("움직임 줄이기", comment: "Roadmap item: reduce motion"),
              detail: NSLocalizedString("움직임 줄이기를 켜면 해가 움직이는 화면 효과가 차분해져요.", comment: "Roadmap item detail: reduce motion")),
        .init(id: "a11y.keyboard", status: .planned,
              title: NSLocalizedString("키보드로 조작하기", comment: "Roadmap item: keyboard control"),
              detail: NSLocalizedString("아이패드에서 키보드만으로 주요 기능을 쓸 수 있어요.", comment: "Roadmap item detail: keyboard control")),
        .init(id: "lang.english", status: .shipped("1.0.1"),
              title: NSLocalizedString("영어 지원", comment: "Roadmap item: English"),
              detail: NSLocalizedString("앱을 영어로도 쓸 수 있어요.", comment: "Roadmap item detail: English")),
        .init(id: "lang.more", status: .shipped("1.0.1"),
              title: NSLocalizedString("더 많은 언어", comment: "Roadmap item: more languages"),
              detail: NSLocalizedString("더 많은 나라 말로 앱을 쓸 수 있게 해요.", comment: "Roadmap item detail: more languages")),
        .init(id: "onboarding", status: .shipped("2026.50.1"),
              title: NSLocalizedString("처음 쓰는 분을 위한 안내", comment: "Roadmap item: onboarding"),
              detail: NSLocalizedString("처음 열었을 때 햇빛을 재고 기록하는 법을 짧게 보여 줘요.", comment: "Roadmap item detail: onboarding")),
        .init(id: "gift", status: .shipped("2026.50.1"),
              title: LeeoGiftText.sendEntry,   // "Pro 선물하기" — LeeoKit 이 가진 문구
              detail: NSLocalizedString("가족이나 친구에게 평생 Pro를 선물할 수 있어요.", comment: "Roadmap item detail: gift lifetime Pro to someone")),
        .init(id: "whatsnew", status: .planned,
              title: NSLocalizedString("업데이트 소식", comment: "Roadmap item: what's new"),
              detail: NSLocalizedString("업데이트 뒤 처음 열 때 무엇이 새로 생겼는지 알려 줘요.", comment: "Roadmap item detail: what's new")),
        .init(id: "tips", status: .planned,
              title: NSLocalizedString("쓰는 요령 알려 주기", comment: "Roadmap item: tips"),
              detail: NSLocalizedString("알아 두면 편한 기능을 알맞은 때에 살짝 알려 줘요.", comment: "Roadmap item detail: tips")),
        .init(id: "haptics", status: .planned,
              title: NSLocalizedString("손끝으로 느끼는 반응", comment: "Roadmap item: haptics"),
              detail: NSLocalizedString("오늘 목표를 채우면 가볍게 떨려서 알려 줘요.", comment: "Roadmap item detail: haptics")),
        .init(id: "shortcuts", status: .shipped("1.1.0"),
              title: NSLocalizedString("Siri와 단축어", comment: "Roadmap item: Siri and Shortcuts"),
              detail: NSLocalizedString("Siri에게 물으면 오늘 쬔 햇빛 시간을 바로 알려 줘요.", comment: "Roadmap item detail: Siri and Shortcuts")),
        .init(id: "sync.icloud", status: .planned,
              title: NSLocalizedString("기기 간 동기화", comment: "Roadmap item: iCloud sync"),
              detail: NSLocalizedString("아이폰과 아이패드에서 같은 햇빛 기록을 이어서 봐요.", comment: "Roadmap item detail: iCloud sync")),
        .init(id: "backup", status: .shipped("1.1.0"),
              title: NSLocalizedString("백업과 내보내기", comment: "Roadmap item: backup and export"),
              detail: NSLocalizedString("햇빛 기록을 파일로 저장하고 다시 불러올 수 있어요.", comment: "Roadmap item detail: backup and export")),
        .init(id: "lock.faceid", status: .planned,
              title: NSLocalizedString("Face ID 잠금", comment: "Roadmap item: Face ID lock"),
              detail: NSLocalizedString("Face ID나 Touch ID로 앱을 잠가 내 기록을 지켜요.", comment: "Roadmap item detail: Face ID lock")),
        .init(id: "fold", status: .shipped("1.1.0"),
              title: NSLocalizedString("펼치는 아이폰 화면", comment: "Roadmap item: foldable iPhone layout"),
              detail: NSLocalizedString("펼치는 아이폰에서 넓은 화면을 두 쪽으로 나눠 써요.", comment: "Roadmap item detail: foldable iPhone layout")),
        .init(id: "autosave", status: .planned,
              title: NSLocalizedString("재던 기록 이어서 하기", comment: "Roadmap item: keep in-progress session"),
              detail: NSLocalizedString("재는 중에 앱이 꺼져도 그때까지 쬔 햇빛이 남아 있어요.", comment: "Roadmap item detail: keep in-progress session")),
        .init(id: "siri-ai", status: .planned,
              title: NSLocalizedString("Siri에게 그냥 말하기", comment: "Roadmap item: ask Siri without naming the app"),
              detail: NSLocalizedString("앱 이름을 말하지 않아도 Siri가 오늘 받은 햇빛을 바로 알려 줘요.", comment: "Roadmap item detail: ask Siri without naming the app")),
        .init(id: "control.start", status: .planned,
              title: NSLocalizedString("제어 센터에서 햇빛 재기", comment: "Roadmap item: Control Center button to start measuring sunlight (Pro)"),
              detail: NSLocalizedString("제어 센터의 단추 하나로 앱을 열지 않고 햇빛 재기를 시작해요.", comment: "Roadmap item detail: Control Center button to start measuring sunlight (Pro)")),
    ]}
}

// MARK: - 화면

/// 설정 ▸ 앞으로 만들 기능. "이런 기능이 있으면 좋겠어요" 는 기능 제안으로 시작하는 피드백 창을 연다.
struct RoadmapScreen: View {
    @State private var showFeedback = false

    var body: some View {
        LeeoRoadmapView<SunlightTrackerSpec>(onSuggest: { showFeedback = true })
            // 피사계 심도: 제안 창이 뜬 동안 뒤의 목록이 물러난다 (LeeoKit 카메라 기법).
            .leeoDepth(showFeedback)
            .sheet(isPresented: $showFeedback) {
                NavigationStack {
                    LeeoFeedbackView<SunlightTrackerSpec>(initialType: .feature)
                }
            }
    }
}
