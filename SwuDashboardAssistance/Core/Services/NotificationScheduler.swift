import Foundation
@preconcurrency import UserNotifications
import SwiftUI
import Combine

@MainActor
public class NotificationScheduler: ObservableObject {
    public static let shared = NotificationScheduler()
    
    @Published public var _dummy: Bool = false
    
    private var isNotificationsEnabled: Bool {
        UserDefaults.standard.bool(forKey: "isNotificationsEnabled")
    }
    
    private init() {
        // Default to true if not set
        if UserDefaults.standard.object(forKey: "isNotificationsEnabled") == nil {
            UserDefaults.standard.set(true, forKey: "isNotificationsEnabled")
        }
    }
    
    public func requestAuthorization() async -> Bool {
        do {
            let center = UNUserNotificationCenter.current()
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            print("Failed to request authorization: \(error)")
            return false
        }
    }
    
    public func schedule(id: String, title: String, body: String, fireDate: Date, userInfo: [AnyHashable: Any] = [:]) async -> Bool {
        guard isNotificationsEnabled else { return false }
        
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized else { return false }
        
        // Skip if fireDate is less than 5 seconds from now
        guard fireDate > Date().addingTimeInterval(5) else { return false }
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.userInfo = userInfo
        
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        do {
            try await center.add(request)
            return true
        } catch {
            print("Failed to schedule notification: \(error)")
            return false
        }
    }
    
    public func cancel(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }
    
    public func cancelAll(prefix: String) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let identifiers = requests.map { $0.identifier }.filter { $0.hasPrefix(prefix) }
            center.removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }
    
    public func pendingRequests() async -> [UNNotificationRequest] {
        return await UNUserNotificationCenter.current().pendingNotificationRequests()
    }
    
    public func scheduleBookingReminder(booking: Booking, minutesBefore: Int = 30) async {
        let fireDate = booking.slot.startTime.addingTimeInterval(-Double(minutesBefore * 60))
        let id = "booking-\(booking.id.uuidString)"
        _ = await schedule(
            id: id,
            title: "เตือนความจำการจองห้อง",
            body: "คุณมีการจอง \(booking.facilityName) ในอีก \(minutesBefore) นาที",
            fireDate: fireDate,
            userInfo: ["kind": "booking", "refId": booking.id.uuidString]
        )
    }
    
    public func scheduleClassReminder(item: DailyScheduleItem, startDate: Date, minutesBefore: Int = 30) async {
        let fireDate = startDate.addingTimeInterval(-Double(minutesBefore * 60))
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        let dateString = formatter.string(from: startDate)
        // basic slug
        let slug = item.title.lowercased().replacingOccurrences(of: " ", with: "-").prefix(20)
        let id = "class-\(dateString)-\(slug)"
        
        _ = await schedule(
            id: id,
            title: "เตรียมตัวเรียน",
            body: "วิชา \(item.title) จะเริ่มในอีก \(minutesBefore) นาที",
            fireDate: fireDate,
            userInfo: ["kind": "class", "refId": String(slug)]
        )
    }

    public func scheduleOpportunityReminder(opportunityTitle: String, deadline: Date) async {
        // Schedule 24 hours before the deadline
        let fireDate = deadline.addingTimeInterval(-24 * 60 * 60)
        let id = "opportunity-\(UUID().uuidString)"
        
        _ = await schedule(
            id: id,
            title: "ใกล้หมดเขตรับสมัคร",
            body: "โอกาสที่คุณสนใจ \"\(opportunityTitle)\" จะหมดเขตในอีก 24 ชั่วโมง",
            fireDate: fireDate,
            userInfo: ["kind": "opportunity"]
        )
    }
}
