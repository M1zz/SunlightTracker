import Foundation
import SwiftUI

// MARK: - 일조량 기록 모델
struct SunlightRecord: Identifiable, Codable {
    let id: UUID
    let date: Date
    var totalMinutes: Int
    var goalMinutes: Int
    var sessions: [SunlightSession]
    var luxReadings: [LuxReading]
    var peakLux: Double
    var averageLux: Double
    var mood: DailyMood?        // 오늘의 기분
    var note: String?           // 한마디 메모
    /// 그중 건강 앱(Apple Watch)에서 받은 분 — 카메라로 잰 구간과 겹치지 않는 몫. 없으면 연동 전 기록.
    var healthMinutes: Int? = nil
    /// 건강 앱 몫으로 배터리를 채워 준 분(가장 많았던 때). 같은 시간으로 두 번 충전하지 않게.
    var healthChargedMinutes: Int? = nil

    var goalProgress: Double {
        guard goalMinutes > 0 else { return 0 }
        return min(Double(totalMinutes) / Double(goalMinutes), 1.0)
    }

    var goalAchieved: Bool {
        totalMinutes >= goalMinutes
    }

    init(id: UUID = UUID(), date: Date = Date(), totalMinutes: Int = 0,
         goalMinutes: Int = 30, sessions: [SunlightSession] = [],
         luxReadings: [LuxReading] = [], peakLux: Double = 0, averageLux: Double = 0,
         mood: DailyMood? = nil, note: String? = nil) {
        self.id = id
        self.date = date
        self.totalMinutes = totalMinutes
        self.goalMinutes = goalMinutes
        self.sessions = sessions
        self.luxReadings = luxReadings
        self.peakLux = peakLux
        self.averageLux = averageLux
        self.mood = mood
        self.note = note
    }
}

// MARK: - 기분 이모지
enum DailyMood: String, Codable, CaseIterable {
    case veryHappy = "😄"
    case happy = "🙂"
    case neutral = "😐"
    case sad = "😔"
    case verySad = "😢"

    var description: String {
        switch self {
        case .veryHappy: return String(localized: "매우 좋음")
        case .happy: return String(localized: "좋음")
        case .neutral: return String(localized: "보통")
        case .sad: return String(localized: "안 좋음")
        case .verySad: return String(localized: "매우 안 좋음")
        }
    }
}

// MARK: - 조도 측정값
struct LuxReading: Identifiable, Codable {
    let id: UUID
    let timestamp: Date
    let lux: Double
    let lightLevel: String
    
    init(id: UUID = UUID(), timestamp: Date = Date(), lux: Double, lightLevel: String) {
        self.id = id
        self.timestamp = timestamp
        self.lux = lux
        self.lightLevel = lightLevel
    }
}

// MARK: - 개별 세션 (조도 기반)
struct SunlightSession: Identifiable, Codable {
    let id: UUID
    let startTime: Date
    var endTime: Date?
    var averageLux: Double
    var peakLux: Double
    var luxSamples: [Double]
    var autoDetected: Bool
    var batteryEarned: Double  // 이 세션에서 획득한 배터리량

    var durationMinutes: Int {
        guard let end = endTime else {
            return Int(Date().timeIntervalSince(startTime) / 60)
        }
        return Int(end.timeIntervalSince(startTime) / 60)
    }

    var luxDescription: String {
        if averageLux >= 10000 { return String(localized: "강한 햇빛") }
        if averageLux >= 1000 { return String(localized: "햇빛") }
        if averageLux >= 300 { return String(localized: "실외/흐림") }
        return String(localized: "약한 빛")
    }

    init(id: UUID = UUID(), startTime: Date = Date(), endTime: Date? = nil,
         averageLux: Double = 0, peakLux: Double = 0, luxSamples: [Double] = [],
         autoDetected: Bool = true, batteryEarned: Double = 0) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.averageLux = averageLux
        self.peakLux = peakLux
        self.luxSamples = luxSamples
        self.autoDetected = autoDetected
        self.batteryEarned = batteryEarned
    }
}

// MARK: - 조도 기록 크기 제한
// 카메라는 최대 0.5초마다 조도를 낸다. 그대로 쌓으면 하루 기록이 끝없이 커지고,
// 90일 치를 저장할 때마다 통째로 다시 쓴다. 쓰는 곳(세션 평균 · 하루 평균)에 충분한 만큼만 남긴다.

extension SunlightRecord {
    /// 하루 조도 기록은 1분에 하나.
    static let readingInterval: TimeInterval = 60

    mutating func addReading(_ reading: LuxReading) {
        if let last = luxReadings.last,
           reading.timestamp.timeIntervalSince(last.timestamp) < Self.readingInterval { return }
        luxReadings.append(reading)
    }

    /// 조도 기록 + 세션 샘플 수.
    var sampleCount: Int {
        luxReadings.count + sessions.reduce(0) { $0 + $1.luxSamples.count }
    }

    /// 예전 버전이 쌓은 기록을 1분에 하나로 줄이고, 세션 샘플도 상한 안으로 줄인다.
    func thinned() -> SunlightRecord {
        var copy = self
        var kept: [LuxReading] = []
        for reading in luxReadings {
            if let last = kept.last,
               reading.timestamp.timeIntervalSince(last.timestamp) < Self.readingInterval { continue }
            kept.append(reading)
        }
        copy.luxReadings = kept
        copy.sessions = sessions.map { session in
            var session = session
            session.capSamples()
            return session
        }
        return copy
    }
}

extension SunlightSession {
    /// 세션 샘플은 평균에만 쓴다 — 이만큼이면 평균이 거의 같다.
    static let maxSamples = 120

    mutating func addSample(_ lux: Double) {
        luxSamples.append(lux)
        capSamples()
    }

    /// 넘치면 하나 걸러 하나만 남긴다(고르게 솎아 평균이 치우치지 않게).
    mutating func capSamples() {
        while luxSamples.count > Self.maxSamples {
            luxSamples = luxSamples.enumerated().filter { $0.offset.isMultiple(of: 2) }.map(\.element)
        }
    }
}

// MARK: - 배터리 상태
struct BatteryStatus: Codable {
    var chargedAmount: Double  // 충전된 배터리량 (0~100%)
    var lastChargeTime: Date   // 마지막 충전 시간

    init(chargedAmount: Double = 0, lastChargeTime: Date = Date()) {
        self.chargedAmount = chargedAmount
        self.lastChargeTime = lastChargeTime
    }
}

// MARK: - 해바라기 건강 상태
struct SunflowerHealth: Codable {
    var currentEnergy: Double   // 현재 에너지 (0~100%)
    var lastUpdateTime: Date    // 마지막 업데이트 시간
    var decayRatePerHour: Double // 시간당 감소율 (기본 2.5%)

    var healthState: HealthState {
        if currentEnergy >= 80 { return .thriving }      // 싱싱
        if currentEnergy >= 50 { return .healthy }       // 건강
        if currentEnergy >= 20 { return .wilting }       // 시들어감
        return .critical                                  // 위험
    }

    enum HealthState: String {
        case thriving = "싱싱함"
        case healthy = "건강함"
        case wilting = "시들어감"
        case critical = "위험"
    }

    init(currentEnergy: Double = 0, lastUpdateTime: Date = Date(), decayRatePerHour: Double = 2.5) {
        self.currentEnergy = currentEnergy
        self.lastUpdateTime = lastUpdateTime
        self.decayRatePerHour = decayRatePerHour
    }
}

// MARK: - 주간 요약
struct WeeklySummary {
    let weekStart: Date
    let records: [SunlightRecord]
    
    var totalMinutes: Int {
        records.reduce(0) { $0 + $1.totalMinutes }
    }
    
    var averageMinutes: Double {
        guard !records.isEmpty else { return 0 }
        return Double(totalMinutes) / Double(records.count)
    }
    
    var goalAchievedDays: Int {
        records.filter { $0.goalAchieved }.count
    }
    
    var averagePeakLux: Double {
        let peaks = records.map(\.peakLux).filter { $0 > 0 }
        guard !peaks.isEmpty else { return 0 }
        return peaks.reduce(0, +) / Double(peaks.count)
    }
}

// MARK: - 앱 설정
struct AppSettings: Codable {
    var dailyGoalMinutes: Int
    var reminderEnabled: Bool
    var reminderTime: Date
    var notifyGoalAchieved: Bool
    var notifyHalfway: Bool
    var autoTrackingEnabled: Bool
    var sunlightThresholdLux: Double
    var outdoorThresholdLux: Double
    var samplingIntervalSeconds: Int
    var nearbyActivityEnabled: Bool

    static let `default` = AppSettings(
        dailyGoalMinutes: 30,
        reminderEnabled: true,
        reminderTime: Calendar.current.date(from: DateComponents(hour: 10, minute: 0)) ?? Date(),
        notifyGoalAchieved: true,
        notifyHalfway: false,
        autoTrackingEnabled: true,
        sunlightThresholdLux: 1000,
        outdoorThresholdLux: 300,
        samplingIntervalSeconds: 10,
        nearbyActivityEnabled: true
    )
}

// MARK: - Nearby Activity: RGB 색상
struct RGBColor: Equatable, Codable {
    let r: Double
    let g: Double
    let b: Double

    var color: Color { Color(red: r, green: g, blue: b) }

    static let yellowTop = RGBColor(r: 1.0, g: 0.85, b: 0.1)
    static let yellowBottom = RGBColor(r: 1.0, g: 0.7, b: 0.0)

    func lerp(to other: RGBColor, t: Double) -> RGBColor {
        let t = max(0, min(1, t))
        return RGBColor(
            r: r + (other.r - r) * t,
            g: g + (other.g - g) * t,
            b: b + (other.b - b) * t
        )
    }
}

// MARK: - 꽃잎 색상 상태
struct PetalColorState: Equatable {
    let gradients: [(top: RGBColor, bottom: RGBColor)]
    let blendFactor: Double

    static func == (lhs: PetalColorState, rhs: PetalColorState) -> Bool {
        guard lhs.gradients.count == rhs.gradients.count else { return false }
        for i in 0..<lhs.gradients.count {
            if lhs.gradients[i].top != rhs.gradients[i].top ||
               lhs.gradients[i].bottom != rhs.gradients[i].bottom { return false }
        }
        return lhs.blendFactor == rhs.blendFactor
    }

    static let defaultYellow: PetalColorState = {
        let grad = (top: RGBColor.yellowTop, bottom: RGBColor.yellowBottom)
        return PetalColorState(gradients: Array(repeating: grad, count: 12), blendFactor: 0)
    }()
}

// MARK: - 공유 색상 테마
struct SharedColorTheme: Equatable {
    let baseHue: Double
    let isLocalVariantA: Bool

    init(seed: UInt64, isLocalVariantA: Bool) {
        var rng = SeedableRNG(seed: seed)
        self.baseHue = Double(rng.next() % 1000) / 1000.0
        self.isLocalVariantA = isLocalVariantA
    }

    func petalGradients() -> [(top: RGBColor, bottom: RGBColor)] {
        var rng = SeedableRNG(seed: UInt64(baseHue * 100000))
        let variantOffset: Double = isLocalVariantA ? 0.03 : -0.03

        return (0..<12).map { _ in
            let hueShift = Double(Int(rng.next() % 150)) / 1000.0 - 0.075
            let hue = (baseHue + hueShift + variantOffset).truncatingRemainder(dividingBy: 1.0)
            let positiveHue = hue < 0 ? hue + 1.0 : hue

            let satTop = 0.75 + Double(rng.next() % 100) / 1000.0
            let briTop = 0.85 + Double(rng.next() % 100) / 1000.0
            let satBot = 0.80 + Double(rng.next() % 50) / 1000.0
            let briBot = 0.70 + Double(rng.next() % 100) / 1000.0

            let top = Self.hsbToRGB(h: positiveHue, s: satTop, b: briTop)
            let bottom = Self.hsbToRGB(h: positiveHue, s: satBot, b: briBot)
            return (top: top, bottom: bottom)
        }
    }

    private static func hsbToRGB(h: Double, s: Double, b: Double) -> RGBColor {
        let c = b * s
        let x = c * (1 - abs((h * 6).truncatingRemainder(dividingBy: 2) - 1))
        let m = b - c
        let (r1, g1, b1): (Double, Double, Double)
        switch h * 6 {
        case 0..<1: (r1, g1, b1) = (c, x, 0)
        case 1..<2: (r1, g1, b1) = (x, c, 0)
        case 2..<3: (r1, g1, b1) = (0, c, x)
        case 3..<4: (r1, g1, b1) = (0, x, c)
        case 4..<5: (r1, g1, b1) = (x, 0, c)
        default:    (r1, g1, b1) = (c, 0, x)
        }
        return RGBColor(r: r1 + m, g: g1 + m, b: b1 + m)
    }
}

// MARK: - 피어 메시지
struct PeerMessage: Codable {
    enum MessageType: String, Codable {
        case trackingState
        case discoveryToken
        case colorSeed
    }
    let type: MessageType
    let trackingPhase: String?
    let tokenData: Data?
    let colorSeed: UInt64?
}

// MARK: - 시드 기반 난수 생성기 (xorshift64)
struct SeedableRNG {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed == 0 ? 1 : seed
    }

    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}

// MARK: - Extensions
extension Date {
    var startOfDay: Date { Calendar.current.startOfDay(for: self) }
    var isToday: Bool { Calendar.current.isDateInToday(self) }
    
    var shortDateString: String {
        let f = DateFormatter()
        f.locale = AppLocale.locale
        f.dateFormat = "M/d (E)"
        return f.string(from: self)
    }
    
    var timeString: String {
        let f = DateFormatter()
        f.locale = AppLocale.locale
        f.setLocalizedDateFormatFromTemplate("jmm")
        return f.string(from: self)
    }
    
    var shortTimeString: String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: self)
    }
}

extension Double {
    var luxFormatted: String {
        if self >= 10000 {
            return String(format: "%.0fk", self / 1000)
        } else if self >= 1000 {
            return String(format: "%.1fk", self / 1000)
        } else {
            return String(format: "%.0f", self)
        }
    }
}

// MARK: - Shared Data Manager
class SharedDataManager {
    static let shared = SharedDataManager()
    private let appGroupID = "group.com.leeo.sunflower"
    private let sharedDefaults: UserDefaults?
    private let widgetDataKey = "widget_data"

    init() {
        sharedDefaults = UserDefaults(suiteName: appGroupID)
    }

    func saveWidgetData(_ data: WidgetData) {
        guard let encoded = try? JSONEncoder().encode(data) else { return }
        sharedDefaults?.set(encoded, forKey: widgetDataKey)
    }

    func loadWidgetData() -> WidgetData? {
        guard let data = sharedDefaults?.data(forKey: widgetDataKey),
              let decoded = try? JSONDecoder().decode(WidgetData.self, from: data) else {
            return nil
        }
        return decoded
    }
    /// 위젯이 열려 있는가(Pro · 페이월 전 설치자 · 아직 팔지 않는 기기). 앱(`SunflowerPro`)이 적고 위젯이 읽는다.
    /// 한 번도 적지 않았으면 열려 있다 — 업데이트 뒤 앱을 열기 전에 올려 둔 위젯이 잠기지 않게.
    var widgetsOpen: Bool {
        get { sharedDefaults?.object(forKey: widgetsOpenKey) as? Bool ?? true }
        set { sharedDefaults?.set(newValue, forKey: widgetsOpenKey) }
    }
    private let widgetsOpenKey = "pro_widgets_open"
}

// MARK: - Widget Data Model
struct WidgetData: Codable {
    let batteryPercentage: Double
    let lastChargeTime: Date
    let sunflowerEnergy: Double
    let healthState: String  // "thriving", "healthy", "wilting", "critical"
    let todayMinutes: Int
    let goalMinutes: Int
    let lastUpdate: Date

    // 트래킹 상태
    let isTracking: Bool
    let isConfirmedOutdoor: Bool
    let currentLux: Double
    let estimatedBatteryGain: Double
    let confirmedElapsedMinutes: Int

    var goalProgress: Double {
        guard goalMinutes > 0 else { return 0 }
        return min(Double(todayMinutes) / Double(goalMinutes), 1.0)
    }
}
