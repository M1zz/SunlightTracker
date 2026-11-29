import Foundation

/// 앱 설정 및 버전 관리
struct AppConfig {
    /// 앱 이름 — 홈 화면 이름(InfoPlist.xcstrings 의 CFBundleDisplayName)을 그 언어로 따른다.
    static var appName: String {
        Bundle.main.localizedInfoDictionary?["CFBundleDisplayName"] as? String
            ?? Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? "햇빛바라기"
    }

    // MARK: - 햇빛 노출 권장사항

    /// 하루 권장 햇빛 노출 시간 (분)
    static let recommendedDailyMinutes = 30

    /// 권장 세션 횟수 (하루)
    static let recommendedSessions = 2...3

    /// 최적 햇빛 시간대 (시작 시간)
    static let optimalStartHour = 10

    /// 최적 햇빛 시간대 (종료 시간)
    static let optimalEndHour = 15

    /// 자외선 차단제 없이 권장되는 최대 시간 (분)
    static let maxMinutesWithoutSunscreen = 30

    // MARK: - 기본 설정

    /// 기본 목표 시간 (분)
    static let defaultGoalMinutes = 30

    /// 기본 햇빛 임계값 (lux)
    static let defaultSunlightThreshold = 1000.0

    /// 기본 실외 임계값 (lux)
    static let defaultOutdoorThreshold = 300.0
}
