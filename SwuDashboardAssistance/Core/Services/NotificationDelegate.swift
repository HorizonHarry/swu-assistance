import Foundation
import UserNotifications

public extension Notification.Name {
    static let swuDeepLink = Notification.Name("swuDeepLink")
}

public class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    public static let shared = NotificationDelegate()
    
    private override init() {
        super.init()
    }
    
    public func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        return [.banner, .sound]
    }
    
    public func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        let userInfo = response.notification.request.content.userInfo
        NotificationCenter.default.post(name: .swuDeepLink, object: nil, userInfo: userInfo)
    }
}
