import CoreSpotlight
import Foundation

/// 햇빛을 받은 날을 아이폰 검색(Spotlight)에 싣는다. 날짜 · 기분 · 한마디로 찾고, 누르면 달력의 그날이 열린다. 무료.
enum DaySpotlight {
    private static let domain = "sunlight-days"

    /// 실려 있던 것을 지우고 지금 기록으로 바꾼다.
    static func index(_ records: [SunlightRecord]) async {
        let index = CSSearchableIndex.default()
        try? await index.deleteSearchableItems(withDomainIdentifiers: [domain])
        try? await index.indexSearchableItems(records.filter { $0.totalMinutes > 0 || $0.note?.isEmpty == false }.map(item))
    }

    static func item(for record: SunlightRecord) -> CSSearchableItem {
        let attributes = CSSearchableItemAttributeSet(contentType: .content)
        let date = record.date.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: AppLocale.locale, calendar: AppLocale.calendar))
        attributes.title = "\(String(localized: "햇빛 기록")) · \(date)"
        attributes.contentDescription = [String(localized: "\(record.totalMinutes)분"), record.mood?.rawValue, record.note]
            .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")
        attributes.contentCreationDate = record.date
        let item = CSSearchableItem(uniqueIdentifier: String(Int(record.date.timeIntervalSince1970)), domainIdentifier: domain, attributeSet: attributes)
        item.expirationDate = .distantFuture
        return item
    }

    /// 검색 결과를 눌러 들어왔을 때 그날.
    static func day(from activity: NSUserActivity) -> Date? {
        (activity.userInfo?[CSSearchableItemActivityIdentifier] as? String)
            .flatMap(TimeInterval.init).map(Date.init(timeIntervalSince1970:))
    }
}
