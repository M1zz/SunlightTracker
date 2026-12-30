import SwiftUI
import LeeoKit

struct HistoryView: View {
    @ObservedObject var manager: SunlightManager
    @ObservedObject private var pro = SunflowerPro.shared
    @State private var selectedPeriod: Period = .week

    /// 월간은 Pro. 막혀 있으면 주간에 머물고 페이월을 띄운다. 지난 날들은 캘린더에서 그대로 보인다.
    private var period: Binding<Period> {
        Binding(get: { selectedPeriod }, set: { new in
            if new == .month, !pro.isOpen {
                pro.present(.monthlyStats)
            } else {
                selectedPeriod = new
            }
        })
    }
    
    enum Period: String, CaseIterable {
        case week = "주간"
        case month = "월간"
    }
    
    private var filteredRecords: [SunlightRecord] {
        let calendar = Calendar.current
        let cutoff: Date
        switch selectedPeriod {
        case .week:
            cutoff = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        case .month:
            cutoff = calendar.date(byAdding: .month, value: -1, to: Date()) ?? Date()
        }
        return manager.weeklyRecords
            .filter { $0.date >= cutoff }
            .sorted { $0.date > $1.date }
    }
    
    private var totalMinutes: Int { filteredRecords.reduce(0) { $0 + $1.totalMinutes } }
    private var averageMinutes: Double {
        guard !filteredRecords.isEmpty else { return 0 }
        return Double(totalMinutes) / Double(filteredRecords.count)
    }
    private var goalDays: Int { filteredRecords.filter { $0.goalAchieved }.count }
    private var avgPeakLux: Double {
        let peaks = filteredRecords.map(\.peakLux).filter { $0 > 0 }
        guard !peaks.isEmpty else { return 0 }
        return peaks.reduce(0, +) / Double(peaks.count)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Picker("기간", selection: period) {
                    ForEach(Period.allCases, id: \.self) { Text(LocalizedStringKey($0.rawValue)).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)

                summarySection
                chartSection
                    // 옆으로 돌리기: 주간과 월간은 같은 기록의 옆자리다 (LeeoKit 카메라 기법).
                    .leeoPan(selectedPeriod == .week ? 0 : 1)
            }
            .padding(.bottom, 30)
        }
        .background(Color(.systemGroupedBackground))
        .onChange(of: pro.isOpen) { _, open in if !open { selectedPeriod = .week } }
    }
    
    // MARK: - Summary
    private var summarySection: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            SummaryCard2(title: String(localized: "총 일조량"), value: String(localized: "\(totalMinutes)분", locale: AppLocale.locale), icon: "leaf.fill", color: Color(red: 0.3, green: 0.7, blue: 0.2))
            SummaryCard2(title: String(localized: "일평균"), value: String(localized: "\(Int(averageMinutes))분", locale: AppLocale.locale), icon: "chart.bar.fill", color: .blue)
            SummaryCard2(title: String(localized: "목표 달성"), value: String(localized: "\(goalDays)일", locale: AppLocale.locale), icon: "checkmark.seal.fill", color: .green)
            SummaryCard2(title: String(localized: "평균 최고조도"), value: avgPeakLux.luxFormatted + " lx", icon: "light.max", color: Color(red: 1.0, green: 0.85, blue: 0.1))
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Chart
    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("일별 일조량 & 조도")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            
            let data = getChartData()
            
            if totalMinutes == 0 {
                // 아직 받은 햇빛이 없으면 빈 막대 대신 아침 들판 한 장
                Text("아직 기록이 없습니다")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 170, alignment: .bottomLeading)
                    .padding(16)
                    .background {
                        Image("EmptySunriseGrass")
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .overlay(LinearGradient(stops: [.init(color: .clear, location: 0.3),
                                                            .init(color: .black.opacity(0.65), location: 1)],
                                                    startPoint: .top, endPoint: .bottom))
                            .accessibilityHidden(true)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            } else {
                // 날짜 축: 아랍어에서도 지난날 → 오늘이 왼쪽에서 오른쪽으로 (시간 축은 뒤집지 않는다)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .bottom, spacing: 6) {
                        ForEach(data, id: \.date) { item in
                            VStack(spacing: 4) {
                                // 목표 달성 시 해바라기 아이콘
                                if item.minutes >= manager.settings.dailyGoalMinutes {
                                    Image(systemName: "leaf.circle.fill")
                                        .font(.caption2)
                                        .foregroundColor(Color(red: 0.3, green: 0.7, blue: 0.2))
                                } else if item.peakLux > 0 {
                                    Text(item.peakLux.luxFormatted)
                                        .font(.caption2)
                                        .foregroundColor(DayPalette.done)
                                }

                                Text("\(item.minutes)")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)

                                RoundedRectangle(cornerRadius: 4)
                                    .fill(
                                        item.minutes >= manager.settings.dailyGoalMinutes ?
                                        Color(red: 0.3, green: 0.7, blue: 0.2) : Color(red: 0.3, green: 0.7, blue: 0.2).opacity(0.4)
                                    )
                                    .frame(
                                        width: 24,
                                        height: max(4, CGFloat(item.minutes) / CGFloat(max(manager.settings.dailyGoalMinutes, 1)) * 100)
                                    )

                                Text(item.dayLabel)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            // 막대 하나 = "10월 3일, 30분, 목표 달성"
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(Text(item.date.formatted(Date.FormatStyle(locale: AppLocale.locale, calendar: AppLocale.calendar).month().day())))
                            .accessibilityValue(item.minutes >= manager.settings.dailyGoalMinutes
                                ? Text("\(item.minutes)분") + Text(verbatim: ", ") + Text("목표 달성")
                                : Text("\(item.minutes)분"))
                        }
                    }
                    .frame(minHeight: 160)
                    .padding(.horizontal, 4)
                }
                .environment(\.layoutDirection, .leftToRight)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .padding(.horizontal, 20)
    }
    
    // MARK: - Helpers
    struct ChartItem {
        let date: Date
        let dayLabel: String
        let minutes: Int
        let peakLux: Double
    }
    
    private func getChartData() -> [ChartItem] {
        let calendar = AppLocale.calendar
        let formatter = DateFormatter()
        formatter.locale = AppLocale.locale
        formatter.dateFormat = "d"
        
        let days = selectedPeriod == .week ? 7 : 30
        var items: [ChartItem] = []
        
        for i in (0..<days).reversed() {
            let date = calendar.date(byAdding: .day, value: -i, to: Date()) ?? Date()
            let record = manager.weeklyRecords.first(where: { calendar.isDate($0.date, inSameDayAs: date) })
            items.append(ChartItem(
                date: date,
                dayLabel: formatter.string(from: date),
                minutes: record?.totalMinutes ?? 0,
                peakLux: record?.peakLux ?? 0
            ))
        }
        return items
    }
}

// MARK: - SummaryCard2
struct SummaryCard2: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.caption).foregroundColor(.secondary)
                Text(value).font(.headline).leeoRolling(value)
            }
            Spacer()
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .accessibilityElement(children: .combine)
    }
}
