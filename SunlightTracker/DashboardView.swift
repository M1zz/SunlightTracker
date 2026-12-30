import SwiftUI
import LeeoKit

struct DashboardView: View {
    @ObservedObject var manager: SunlightManager
    @ObservedObject private var pro = SunflowerPro.shared
    @State private var showManualEntry = false
    @State private var manualMinutes: Double = 15
    @State private var hasAutoStarted = false

    /// 스토어 스크린샷용: Debug 빌드에서만 `-ScreenshotIdle YES` 로 열자마자 감지를 시작하지 않는다(대기 화면을 찍는다).
    private static var screenshotIdle: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "ScreenshotIdle")
        #else
        return false
        #endif
    }
    /// 첫 실행 안내에서 [나중에] 를 고르면 이번 실행에서는 저절로 재기 시작하지 않는다(카메라도 묻지 않는다).
    /// 큰 단추를 누르거나 다음에 열 때부터는 평소대로.
    @MainActor static var holdAutoStart = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 큰 숫자도 글자 크기 설정을 따라 커지게
    @ScaledMetric(relativeTo: .largeTitle) private var bigNumberSize: CGFloat = 48

    private var currentSessionMinutes: Int {
        guard let session = manager.currentSession else { return 0 }
        return max(Int(Date().timeIntervalSince(session.startTime) / 60), 0)
    }

    private var displayMinutes: Int {
        if manager.isConfirmedOutdoor {
            return manager.todayRecord.totalMinutes + manager.confirmedElapsedMinutes
        }
        return manager.todayRecord.totalMinutes + (manager.isSunlightDetected ? currentSessionMinutes : 0)
    }

    private var displayProgress: Double {
        guard manager.todayRecord.goalMinutes > 0 else { return 0 }
        return min(Double(displayMinutes) / Double(manager.todayRecord.goalMinutes), 1.0)
    }

    var body: some View {
        NavigationStack {
        ScrollView {
            VStack(spacing: 28) {
                // 햇빛 배터리 (히어로)
                sunGauge

                // 함께 트래킹 배지
                if manager.nearbyManager.isSharedActivityActive {
                    NearbyActivityBadge(
                        friendName: manager.nearbyManager.connectedPeerNames.first,
                        peerCount: manager.nearbyManager.connectedPeerCount,
                        distance: manager.nearbyManager.nearbyPeerDistance
                    )
                }

                // 오늘 밖에 있던 시간
                todayCard

                // 목표를 채운 날이 쌓였을 때만, 드물게 응원을 부탁한다. 햇빛을 재는 동안에는 묻지 않는다 (모달 아님)
                // 응원 부탁은 이미 Pro 를 가진 사람에게만 — 무료로 쓰는 사람에게 돈 이야기를 두 번 하지 않는다.
                if manager.trackingPhase == .idle, pro.hasPro {
                    LeeoTipAskSlot<SunlightTrackerSpec>(tipJar: SunlightTrackerSpec.tipJar,
                                                        reached: SunlightTipMoments.reached(goalDays: manager.weeklyRecords.filter(\.goalAchieved).count))
                }

                // 하나의 큰 버튼: 나가기 · 찾는 중 · 그만 받기
                actionButton

                // 밖에 있을 때만: 지금 하늘을 하늘색 앱에 한 장
                if manager.isConfirmedOutdoor {
                    skyCaptureLink
                        .padding(.top, -12)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 30)
        }
        // 화면 전체가 하늘 하나: 카드 없이 그 위에 해 · 숫자 · 단추만 둔다
        .background(
            ZStack {
                LinearGradient(colors: [DayPalette.skyTop, DayPalette.skyBottom], startPoint: .top, endPoint: .bottom)
                // 하늘 아래로 햇빛 든 산책길이 드러난다 — 날마다 다른 길
                HorizonPhoto(name: HorizonPhoto.walkOfToday)
            }
            // 밖에서 햇빛을 받는 동안에는 하늘에서 빛줄기가 내려온다 (LeeoKit 효과).
            .leeoSunbeams(manager.isConfirmedOutdoor, level: .subtle)
            .ignoresSafeArea()
        )
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            // 센서는 SunlightManager init에서 자동 시작됨
            // 트래킹(햇빛 감지)은 사용자가 시작하거나 자동 감지로 전환
            if !hasAutoStarted && manager.trackingPhase == .idle && !Self.screenshotIdle && !Self.holdAutoStart {
                manager.startTracking()
                hasAutoStarted = true
            }
            // 확인 후 트래킹 중이면 화면 진입 시 즉시 재측정
            manager.refreshLuxReading()
        }
        .sheet(isPresented: $showManualEntry) {
            manualEntrySheet
        }
        // 처음 만나는 친구와 함께 받기 전 확인
        .alert(
            "\u{1F33B} \(manager.nearbyManager.pendingFriendRequest ?? String(localized: "친구"))이(가) 옆에서 햇빛을 받고 있어요!",
            isPresented: Binding(
                get: { manager.nearbyManager.pendingFriendRequest != nil },
                set: { if !$0 { manager.nearbyManager.declinePendingFriend() } }
            )
        ) {
            Button("같이 받기 \u{1F49B}") { manager.nearbyManager.approvePendingFriend() }
            Button("다음에", role: .cancel) { manager.nearbyManager.declinePendingFriend() }
        } message: {
            Text("같이 받으면 햇살이 알록달록 물들고, 친구 탭에 함께한 기록이 남아요.")
        }
        } // NavigationStack
    }

    // MARK: - 햇빛 배터리
    /// 밖에 있는 동안은 지금까지 받은 만큼 미리 채워 보인다.
    private var liveEnergy: Double {
        let base = manager.sunflowerHealth.currentEnergy
        return manager.isConfirmedOutdoor ? min(100, base + manager.estimatedBatteryGain) : base
    }

    private var sunGauge: some View {
        SunGaugeView(
            level: liveEnergy,
            hoursLeft: liveEnergy / max(manager.sunflowerHealth.decayRatePerHour, 0.1),
            isCharging: manager.isConfirmedOutdoor,
            petals: manager.petalColorState
        )
        // 배터리가 가득 차면 해 둘레에 반짝이가 인다.
        .leeoSparkle(liveEnergy >= 100, level: .subtle)
        .padding(.top, 8)
    }

    // MARK: - 오늘 밖에 있던 시간 (글자 없이 숫자와 막대로)
    /// 굵은 숫자 하나와 가는 목표, 그 아래 가는 막대. 카드 없이 하늘 위에 바로 선다.
    private var todayCard: some View {
        let done = displayProgress >= 1.0
        return VStack(spacing: 14) {
            HStack(alignment: .center) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(verbatim: "\(displayMinutes)")
                    .font(.system(size: bigNumberSize * 1.2, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .foregroundStyle(DayPalette.ink)
                (Text(verbatim: "/ ") + Text("\(manager.settings.dailyGoalMinutes)분"))
                    .font(.system(.title2, design: .rounded).weight(.light))
                    .foregroundStyle(DayPalette.inkSoft)
                if done {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(DayPalette.done)
                        .accessibilityHidden(true)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(Text("오늘의 햇빛"))
            .accessibilityValue(Text("\(displayMinutes) / \(manager.settings.dailyGoalMinutes)분"))
                Spacer(minLength: 12)
                // 밖에 있던 시간을 손으로 더하는 길: 숫자 바로 옆의 큰 ＋ 하나
                Button { showManualEntry = true } label: {
                    Image(systemName: "plus")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(DayPalette.ink)
                        .frame(width: 56, height: 56)
                        .background(Circle().fill(DayPalette.track.opacity(0.55)))
                        .overlay(Circle().strokeBorder(DayPalette.inkSoft.opacity(0.5), lineWidth: 1))
                }
                .accessibilityLabel(Text("야외 시간 직접 추가"))
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(DayPalette.track)
                    Capsule()
                        .fill(done ? DayPalette.done : DayPalette.find)
                        .frame(width: max(8, geo.size.width * displayProgress))
                        .animation(.easeInOut(duration: 0.8), value: displayProgress)
                }
            }
            .frame(height: 8)
            .accessibilityHidden(true)
            if let fromWatch = manager.todayRecord.healthMinutes, fromWatch > 0 {
                Label { Text(verbatim: "\(fromWatch)") } icon: { Image(systemName: "applewatch") }
                    .font(.subheadline.weight(.light))
                    .foregroundStyle(DayPalette.inkSoft)
                    .leeoRolling(fromWatch)
            }
        }
    }

    // MARK: - 큰 버튼 하나: 나가기 → 찾는 중 → 받는 중(그만 받기)
    private var actionButton: some View {
        let phase = manager.trackingPhase
        let icon: String
        let title: LocalizedStringKey
        let fill: Color
        switch phase {
        case .confirmed:
            icon = "stop.fill"; title = "오늘은 그만 받기"; fill = DayPalette.done
        case .detecting:
            icon = "sun.max.fill"; title = "햇빛 찾는 중"; fill = DayPalette.find
        default:
            icon = "sun.max.fill"; title = "햇빛 받으러 가기"; fill = DayPalette.go
        }
        return Button {
            withAnimation(.spring(duration: 0.3)) {
                switch phase {
                case .confirmed: manager.finishTracking()
                case .detecting: manager.cancelDetecting()
                default: manager.startTracking()
                }
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title.weight(.bold))
                    .symbolEffect(.pulse, isActive: phase == .detecting && !reduceMotion)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.title2.weight(.bold))
            }
            .frame(maxWidth: .infinity, minHeight: 72)
            .foregroundStyle(DayPalette.onAction)
            .background(Capsule().fill(fill))
            .shadow(color: fill.opacity(0.25), radius: 12, y: 6)
        }
    }

    // MARK: - 하늘색으로 넘기기
    /// 하늘색의 찍는 화면을 연다(skydex://handoff/capture). 하늘색이 없으면 App Store 의 하늘색 페이지.
    private var skyCaptureLink: some View {
        Button {
            guard let capture = URL(string: "skydex://handoff/capture"),
                  let store = URL(string: "https://apps.apple.com/app/id6802295390") else { return }
            UIApplication.shared.open(capture) { opened in
                if !opened { UIApplication.shared.open(store) }
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "camera.fill")
                    .font(.footnote)
                    .accessibilityHidden(true)
                Text("하늘색으로 지금 하늘 한 장")
                    .font(.footnote.weight(.medium))
            }
            .foregroundStyle(DayPalette.inkSoft)
            .padding(.vertical, 8)
        }
    }

    // MARK: - Manual Entry
    private var manualEntrySheet: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // 24단계 슬라이더 대신 큰 선택지 넷
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) {
                    ForEach([15, 30, 45, 60], id: \.self) { minutes in
                        let selected = Int(manualMinutes) == minutes
                        Button { manualMinutes = Double(minutes) } label: {
                            Text("\(minutes)분")
                                .font(.system(.title2, design: .rounded).weight(.bold))
                                .frame(maxWidth: .infinity, minHeight: 64)
                                .foregroundStyle(selected ? DayPalette.onAction : DayPalette.ink)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(selected ? DayPalette.go : DayPalette.track.opacity(0.45)))
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
                .padding(.horizontal)

                Button(action: {
                    manager.addManualSession(minutes: Int(manualMinutes))
                    showManualEntry = false
                }) {
                    Text("추가하기")
                        .font(.headline)
                        .foregroundStyle(DayPalette.onAction)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(DayPalette.go, in: RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 20)
            .navigationTitle("수동 입력")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { showManualEntry = false } label: { Label("취소", systemImage: "xmark") }
                }
            }
        }
        .presentationDetents([.medium])
    }

}

// MARK: - Pulse Modifier
struct PulseModifier: ViewModifier {
    @State private var isPulsing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing && !reduceMotion ? 1.3 : 1.0)
            .opacity(isPulsing && !reduceMotion ? 0.5 : 1.0)
            .animation(reduceMotion ? nil : .easeInOut(duration: 1).repeatForever(autoreverses: true), value: isPulsing)
            .onAppear { isPulsing = true }
    }
}

// MARK: - Nearby Activity Badge
struct NearbyActivityBadge: View {
    var friendName: String? = nil
    let peerCount: Int
    let distance: Float?

    private var title: String {
        if let friendName, peerCount <= 1 {
            return String(localized: "\(friendName)이(가) 옆에서 같이 받는 중!")
        }
        return String(localized: "\(peerCount)명이랑 같이 받는 중!", locale: AppLocale.locale)
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "person.2.fill")
                .font(.subheadline)
                .foregroundStyle(DayPalette.go)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(DayPalette.ink)
                if let dist = distance {
                    Text("바로 옆 \(dist, specifier: "%.1f")m \u{1F31E}")
                        .font(.caption)
                        .foregroundStyle(DayPalette.inkSoft)
                }
            }

            Spacer()

            Circle()
                .fill(DayPalette.go)
                .frame(width: 9, height: 9)
                .modifier(PulseModifier())
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(DayPalette.go.opacity(0.10))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(DayPalette.go.opacity(0.45), lineWidth: 1.5)
                )
        )
        .transition(.scale.combined(with: .opacity))
    }
}

// MARK: - 오늘 화면의 색
/// 에셋에 라이트 · 다크 · 고대비 값이 따로 있다. 글자와 바탕은 WCAG 4.5:1 이상으로 맞췄다
/// (단추 글자 5.2 이상, 큰 글자 10 이상). 새 색을 더할 때도 네 경우를 모두 채운다.
enum DayPalette {
    static let skyTop = Color("DaySkyTop")
    static let skyBottom = Color("DaySkyBottom")
    /// 큰 숫자 · 제목
    static let ink = Color("DayInk")
    /// 목표 · 보조 글
    static let inkSoft = Color("DayInkSoft")
    /// 해 뒤의 둥근 하늘 (앱 아이콘과 같은 파랑)
    static let disc = Color("DayDisc")
    static let track = Color("DayTrack")
    /// 단추: 나가기 · 찾는 중 · 다 채움(그만 받기)
    static let go = Color("DayGo")
    static let find = Color("DayFind")
    static let done = Color("DayDone")
    /// 단추 위 글자
    static let onAction = Color("DayOnAction")
}

// MARK: - 하늘 아래 산책길 사진
/// 하늘 바탕의 아래쪽에 햇빛 든 길 사진을 깔고, 위쪽은 하늘로 녹아들게 한다.
/// 꾸밈이라 읽지 않는다. 사진 출처는 docs/engineering/photo-credits.md.
struct HorizonPhoto: View {
    let name: String
    /// 화면 높이 중 사진이 차지하는 몫 (그 위쪽 절반은 하늘로 흐려진다)
    var share: CGFloat = 0.45
    @Environment(\.colorScheme) private var colorScheme

    /// 오늘 화면의 산책길 — 날마다 다른 길이 나온다
    static let walks = ["WalkGoldenPath", "WalkSunnyTrail", "WalkGreenPath", "WalkMorningSteps"]
    static var walkOfToday: String {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: .now) ?? 0
        return walks[day % walks.count]
    }

    var body: some View {
        GeometryReader { geo in
            Image(name)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: geo.size.width, height: geo.size.height * share)
                .clipped()
                // 밤 화면에서는 눌러 어둡게 — 하늘색과 글자가 그대로 읽히게
                .overlay(Color.black.opacity(colorScheme == .dark ? 0.5 : 0))
                .mask(LinearGradient(stops: [.init(color: .clear, location: 0),
                                             .init(color: .black.opacity(0.85), location: 0.6),
                                             .init(color: .black, location: 1)],
                                     startPoint: .top, endPoint: .bottom))
                .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Color Extension
extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            return nil
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
