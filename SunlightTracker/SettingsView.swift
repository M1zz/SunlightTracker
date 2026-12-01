import SwiftUI
import CoreTransferable
import LeeoKit

struct SettingsView: View {
    @ObservedObject var manager: SunlightManager
    @ObservedObject var notificationManager: NotificationManager
    @State private var showingResetAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                // Pro 는 언제나 맨 위: 햇빛바라기 Pro · 구독 관리 · 평생으로 바꾸기 · 구매 복원
                ProSettingsSection()

                // 목표: 23단계 슬라이더 대신 네 가지. 고르는 이유(건강 효과)를 선택지에 바로 붙인다.
                Section {
                    ForEach(GoalChoice.all) { choice in
                        goalRow(choice)
                    }
                    // 예전에 슬라이더로 고른 값이면 그대로 보이게 남긴다
                    if !GoalChoice.all.contains(where: { $0.minutes == manager.settings.dailyGoalMinutes }) {
                        HStack {
                            Text("\(manager.settings.dailyGoalMinutes)분")
                            Spacer()
                            Image(systemName: "checkmark").foregroundStyle(DayPalette.go)
                                .accessibilityHidden(true)
                        }
                        .accessibilityAddTraits(.isSelected)
                    }
                } header: {
                    Label("일일 목표", systemImage: "sun.max.fill")
                } footer: {
                    Text("출처: Huberman Lab, BMC Public Health 2025, PMC, Anderson 2024, University of Southampton 연구")
                }
                
                // 건강 앱: Apple Watch 가 잰 햇빛 시간
                if DaylightHealth.isAvailable {
                    Section {
                        Toggle(isOn: Binding(
                            get: { manager.daylightFromHealth },
                            set: { on in Task { await manager.setDaylightFromHealth(on) } }
                        )) {
                            Label("Apple Watch 햇빛 시간 받기", systemImage: "applewatch")
                        }
                        .tint(DayPalette.go)
                    } header: {
                        Label("건강 앱", systemImage: "heart.text.square")
                    } footer: {
                        Text("Apple Watch가 잰 ‘햇빛 아래 있었던 시간’을 건강 앱에서 읽어 오늘 햇빛에 더해요. 앱을 켜 두지 않아도 배터리가 차요. 카메라로 잰 시간과 겹치면 한 번만 세고, 건강 데이터는 기기 밖으로 나가지 않아요.")
                    }
                }

                // 자동 트래킹 하나만 위에 두고, 조도 기준 · 작동 원리는 한 단계 안으로
                Section {
                    Toggle(isOn: $manager.settings.autoTrackingEnabled) {
                        Label("자동 트래킹", systemImage: "camera.metering.spot")
                    }
                    NavigationLink {
                        sensorScreen
                    } label: {
                        Label("조도 센서", systemImage: "light.max")
                    }
                }

                // 소셜 기능
                Section {
                    Toggle(isOn: $manager.settings.nearbyActivityEnabled) {
                        Label("함께 트래킹", systemImage: "person.2.fill")
                    }
                } header: {
                    Label("소셜", systemImage: "person.2")
                } footer: {
                    Text("근처에서 같은 앱을 사용하는 사람과 함께 햇빛을 받으면 햇살이 알록달록하게 물들고, 친구 탭에 함께한 기록이 쌓입니다. 물든 색은 3일에 걸쳐 서서히 원래 색으로 돌아옵니다.")
                }

                // Notification Section
                Section {
                    Toggle(isOn: $manager.settings.reminderEnabled) {
                        Label("일일 리마인더", systemImage: "bell.fill")
                    }

                    if manager.settings.reminderEnabled {
                        DatePicker("알림 시간", selection: $manager.settings.reminderTime, displayedComponents: .hourAndMinute)
                    }

                    Toggle(isOn: $manager.settings.notifyGoalAchieved) {
                        Label("목표 달성 알림", systemImage: "checkmark.circle.fill")
                    }
                } header: {
                    Label("알림", systemImage: "bell")
                }

                // 지원
                Section {
                    LeeoSupportSection<SunlightTrackerSpec>()
                    NavigationLink(LeeoRoadmapText.entry) { RoadmapScreen() }
                    LeeoShareAppLink<SunlightTrackerSpec>()
                    // 개발자 응원하기 — 판매 중인 팁이 있어야 선다.
                    LeeoTipJarLink<SunlightTrackerSpec>(tipJar: SunlightTrackerSpec.tipJar)
                } header: {
                    Label("지원", systemImage: "heart.text.square")
                }

                // Data Section
                Section {
                    // 기본 내보내기는 늘 무료다.
                    ShareLink(item: SunlightCSV(records: manager.weeklyRecords),
                              preview: SharePreview(String(localized: "햇빛 기록"))) {
                        Label("기록 내보내기 (CSV)", systemImage: "square.and.arrow.up")
                    }
                    .disabled(manager.weeklyRecords.isEmpty)

                    Button(role: .destructive) {
                        showingResetAlert = true
                    } label: {
                        Label("데이터 초기화", systemImage: "trash")
                    }
                } header: {
                    Label("데이터", systemImage: "externaldrive")
                } footer: {
                    Text("최근 90일 기록을 날짜마다 한 줄씩 표로 내보내요. 숫자 앱이나 엑셀에서 열 수 있어요.")
                }
            }
            .tint(DayPalette.go)
            .navigationTitle("설정")
            .onChange(of: manager.settings.dailyGoalMinutes) { _, _ in manager.saveSettings() }
            .onChange(of: manager.settings.outdoorThresholdLux) { _, _ in manager.saveSettings() }
            .onChange(of: manager.settings.sunlightThresholdLux) { _, _ in manager.saveSettings() }
            .onChange(of: manager.settings.autoTrackingEnabled) { _, _ in manager.saveSettings() }
            .onChange(of: manager.settings.nearbyActivityEnabled) { _, _ in manager.saveSettings() }
            .onChange(of: manager.settings.reminderEnabled) { _, newValue in
                if newValue {
                    notificationManager.requestAuthorization()
                    notificationManager.scheduleReminder(at: manager.settings.reminderTime)
                } else {
                    notificationManager.cancelAll()
                }
                manager.saveSettings()
            }
            .alert("데이터 초기화", isPresented: $showingResetAlert) {
                Button("취소", role: .cancel) {}
                Button("초기화", role: .destructive) {
                    manager.weeklyRecords = []
                    manager.todayRecord = SunlightRecord(goalMinutes: manager.settings.dailyGoalMinutes)
                    manager.saveRecords()
                }
            } message: {
                Text("모든 일조량 기록이 삭제됩니다. 이 작업은 되돌릴 수 없습니다.")
            }
        }
    }

    // MARK: - 목표 한 줄
    private func goalRow(_ choice: GoalChoice) -> some View {
        let selected = manager.settings.dailyGoalMinutes == choice.minutes
        return Button {
            manager.settings.dailyGoalMinutes = choice.minutes
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(choice.title).foregroundStyle(.primary)
                    Text(choice.detail).font(.footnote).foregroundStyle(.secondary)
                }
                Spacer()
                if selected {
                    Image(systemName: "checkmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(DayPalette.go)
                        .accessibilityHidden(true)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    // MARK: - 조도 센서 (한 단계 안)
    private var sensorScreen: some View {
        Form {
            Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("실외 판정 기준")
                            Spacer()
                            Text("\(Int(manager.settings.outdoorThresholdLux)) Lux")
                                .foregroundStyle(DayPalette.find).font(.subheadline.bold())
                        }
                        Slider(
                            value: $manager.settings.outdoorThresholdLux,
                            in: 100...2000, step: 50
                        )
                        .tint(DayPalette.find)
                        .accessibilityLabel(Text("실외 판정 기준"))
                        .accessibilityValue(Text(verbatim: "\(Int(manager.settings.outdoorThresholdLux)) Lux"))
                        HStack {
                            Text("100 (흐림)").font(.caption2).foregroundColor(.secondary)
                            Spacer()
                            Text("2000 (맑음)").font(.caption2).foregroundColor(.secondary)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("햇빛 판정 기준")
                            Spacer()
                            Text("\(Int(manager.settings.sunlightThresholdLux)) Lux")
                                .foregroundStyle(DayPalette.go).font(.subheadline.bold())
                        }
                        Slider(
                            value: $manager.settings.sunlightThresholdLux,
                            in: 500...5000, step: 100
                        )
                        .tint(DayPalette.go)
                        .accessibilityLabel(Text("햇빛 판정 기준"))
                        .accessibilityValue(Text(verbatim: "\(Int(manager.settings.sunlightThresholdLux)) Lux"))
                        HStack {
                            Text("500").font(.caption2).foregroundColor(.secondary)
                            Spacer()
                            Text("5000").font(.caption2).foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Label("조도 센서", systemImage: "light.max")
                } footer: {
                    Text("실외 판정 기준 이상의 조도가 감지되면 자동으로 세션이 시작됩니다. 일반적으로 실외는 300~1000 Lux, 직사광선은 10,000 Lux 이상입니다.")
                }
                
                Section {
                    InfoRow(title: String(localized: "카메라 기반 측정"), detail: String(localized: "후면 카메라의 ISO/노출 데이터로 주변 조도(Lux)를 추정합니다"))
                    InfoRow(title: String(localized: "배터리 절약"), detail: String(localized: "최저 해상도 카메라를 사용하여 배터리 소모를 최소화합니다"))
                    InfoRow(title: String(localized: "정확도"), detail: String(localized: "카메라 기반 추정값으로, 전문 조도계와 차이가 있을 수 있습니다"))
                } header: {
                    Label("작동 원리", systemImage: "questionmark.circle")
                }
        }
        .navigationTitle("조도 센서")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct InfoRow: View {
    let title: String
    let detail: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.subheadline)
            Text(detail).font(.caption).foregroundColor(.secondary)
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - 기록 내보내기

/// 날짜마다 한 줄인 CSV. 머리줄은 그 언어로, 날짜는 ISO(yyyy-MM-dd)로 적어 어느 표 앱에서도 정렬된다.
struct SunlightCSV: Transferable {
    let records: [SunlightRecord]

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { csv in
            Data(csv.text.utf8)
        }
        .suggestedFileName("Sunlight.csv")
    }

    var text: String {
        let header = [
            String(localized: "날짜", comment: "CSV column: date"),
            String(localized: "햇빛 시간(분)", comment: "CSV column: minutes of sunlight"),
            String(localized: "목표(분)", comment: "CSV column: daily goal in minutes"),
            String(localized: "목표 달성", comment: "CSV column: goal met (yes/no)"),
            String(localized: "세션 수", comment: "CSV column: number of sessions"),
            String(localized: "최고 조도(lx)", comment: "CSV column: peak lux"),
            String(localized: "평균 조도(lx)", comment: "CSV column: average lux"),
            String(localized: "기분", comment: "CSV column: mood"),
            String(localized: "한마디", comment: "CSV column: note"),
        ]
        let dayFormat = Date.ISO8601FormatStyle(timeZone: .current).year().month().day()
        let rows = records.sorted { $0.date < $1.date }.map { r in
            [
                r.date.formatted(dayFormat),
                "\(r.totalMinutes)",
                "\(r.goalMinutes)",
                r.goalAchieved ? String(localized: "예", comment: "CSV value: yes") : String(localized: "아니요", comment: "CSV value: no"),
                "\(r.sessions.count)",
                "\(Int(r.peakLux))",
                "\(Int(r.averageLux))",
                r.mood?.description ?? "",
                r.note ?? "",
            ]
        }
        // 엑셀이 한글을 깨뜨리지 않게 BOM 을 앞에 둔다.
        return "\u{FEFF}" + ([header] + rows).map { $0.map(Self.escape).joined(separator: ",") }.joined(separator: "\r\n")
    }

    /// 쉼표 · 따옴표 · 줄바꿈이 든 칸은 따옴표로 감싼다.
    private static func escape(_ field: String) -> String {
        guard field.contains(where: { $0 == "," || $0 == "\"" || $0.isNewline }) else { return field }
        return "\"" + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}

/// 하루 목표의 네 가지. 문구는 '햇빛의 건강 효과' 에 쓰던 번역을 그대로 쓴다.
struct GoalChoice: Identifiable {
    let minutes: Int
    let title: String
    let detail: String
    var id: Int { minutes }

    static let all: [GoalChoice] = [
        GoalChoice(minutes: 15, title: String(localized: "15분 - 세로토닌 활성화"), detail: String(localized: "뇌에서 세로토닌 분비가 증가하여 기분이 개선됩니다")),
        GoalChoice(minutes: 30, title: String(localized: "30분 - 수면 & 스트레스"), detail: String(localized: "수면 시간 23분 단축, 코르티솔 25% 감소 효과")),
        GoalChoice(minutes: 45, title: String(localized: "45분 - 우울증 최적 치료"), detail: String(localized: "우울증 증상 개선에 가장 효과적인 노출 시간입니다")),
        GoalChoice(minutes: 60, title: String(localized: "60분 - 수면 대폭 개선"), detail: String(localized: "불면증 환자 수면시간 51분 증가, 혈압 11% 감소")),
    ]
}
