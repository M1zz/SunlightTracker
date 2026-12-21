import SwiftUI
import LeeoKit

@main
struct SunlightTrackerApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(Onboarding.seenKey) private var hasSeenOnboarding = false

    init() {
        // 실행 기록 + 익명 사용 통계·크래시 진단(FeedbackHub)을 한 번에 켠다.
        LeeoKit.bootstrap(SunlightTrackerSpec.self)
        // 건강 앱이 새 햇빛 기록으로 앱을 뒤에서 깨울 때도 받을 수 있게 화면보다 먼저 만든다.
        _ = SunlightManager.shared
        Onboarding.markSeenIfExistingUser()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                // 첫 실행 안내가 끝나야 오늘 화면이 선다. 그래야 카메라 물음 · 만족도 · 할인 배너 · 요금제가
                // 안내 위에 겹치지 않고 안내 뒤로 미뤄진다.
                if let shot = ReviewShot.view {
                    shot
                } else if hasSeenOnboarding || Onboarding.isScreenshotRun {
                    root
                } else {
                    OnboardingView(goalMinutes: SunlightManager.shared.settings.dailyGoalMinutes) { startNow in
                        DashboardView.holdAutoStart = !startNow
                        hasSeenOnboarding = true
                    }
                    // 안내를 보는 사이 기록이 들어오면(되살리기 등) 이미 쓰던 사람이다 — 바로 닫는다.
                    .onReceive(SunlightManager.shared.$weeklyRecords) { records in
                        if !records.isEmpty, !Onboarding.isForced { hasSeenOnboarding = true }
                    }
                    // 화면을 통째로 갈아 끼우는 안내라 LeeoKit 이 못 알아챈다 — 이번 실행에는 묻지 않게 알린다.
                    .onAppear { LeeoPromptStage.shared.quietAsks() }
                }
            }
            // 아랍어에서 숫자 · 달력을 0~9 · 그레고리력으로 (→ AppLocale)
            .appLocale()
        }
        .onChange(of: scenePhase) { _, phase in
            // 기록한 날들을 아이폰 검색에 다시 싣는다 (→ DaySpotlight.swift).
            if phase == .background { Task { await DaySpotlight.index(SunlightManager.shared.weeklyRecords) } }
            guard phase == .active else { return }
            Task { await SunlightManager.shared.syncDaylightFromHealth() }
            // 영수증 · 상품을 다시 읽고 위젯에 같은 답을 비춘다. 구독 졸업 때가 됐으면 여기서 뜬다.
            Task { await SunflowerPro.shared.refresh() }
        }
    }

    private var root: some View {
        ContentView()
            .leeoSatisfactionCheck(SunlightTrackerSpec.self)
            // 개발자가 보낸 의견에 답장하면, 앱이 앞으로 올 때 답장을 시트로 보여 준다 (LeeoKit).
            .leeoFeedbackReplyNotice(SunlightTrackerSpec.self)
            // Pro 가 되면 콘페티, 모든 사용자는 한 번 감사 인사 (LeeoKit — 판정은 LeeoStore 가 저절로)
            .leeoCelebrations(appName: Bundle.main.localizedInfoDictionary?["CFBundleDisplayName"] as? String ?? SunlightTrackerSpec.appName)
            // 팁 상품을 불러오고 끝나지 않은 팁을 마저 센다 (팁은 Pro 의 LeeoStore 와 따로 혼자)
            .task { await SunlightTrackerSpec.tipJar.startStandalone() }
            .task { await SunflowerPro.shared.refresh() }
    }
}

/// 인앱 상품 심사 이미지 — `-reviewShot <선물 상품 ID> -reviewShotPrice '$17.99'` 로 띄우면
/// 선물 화면을 결제 없이 그린다(LeeoKit `LeeoGiftView(previewPrice:)`). 출시 빌드에는 없다.
enum ReviewShot {
    @MainActor static var view: AnyView? {
        #if DEBUG
        let defaults = UserDefaults.standard
        guard defaults.string(forKey: "reviewShot") == ProProduct.gift,
              let gift = SunflowerPro.shared.store.gift else { return nil }
        return AnyView(NavigationStack {
            LeeoGiftView<SunlightTrackerSpec>(previewPrice: defaults.string(forKey: "reviewShotPrice") ?? "$17.99", gift: gift)
                .navigationTitle(LeeoGiftText.sendEntry)
                .navigationBarTitleDisplayMode(.inline)
        })
        #else
        return nil
        #endif
    }
}
