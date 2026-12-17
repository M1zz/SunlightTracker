import Foundation
import UserNotifications

class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    @Published var isAuthorized = false
    
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async {
                self.isAuthorized = granted
            }
        }
    }
    
    func scheduleReminder(at time: Date) {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "햇빛 배터리가 줄어들고 있어요")
        content.body = String(localized: "햇빛을 쐬러 나가볼까요? 잠깐만 걸어도 기분 전환이 돼요.")
        content.sound = .default
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "daily_reminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func scheduleGoalAchieved(minutes: Int) {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "오늘 햇빛 목표를 채웠어요")
        content.body = String(localized: "오늘 \(minutes)분 동안 햇빛을 받았어요. 대단해요!", locale: AppLocale.locale)
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "goal_achieved",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
