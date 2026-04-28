//
//  SwuDashboardAssistanceApp.swift
//  SwuDashboardAssistance
//
//  Created by Siwakorn Phanitphichetvong on 18/4/2569 BE.
//

import SwiftUI
import UserNotifications

@main
struct SwuDashboardAssistanceApp: App {
    init() {
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
