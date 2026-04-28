import SwiftUI

public struct SettingsView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @AppStorage("appLanguage") private var appLanguage: String = "th"
    @AppStorage("isNotificationsEnabled") private var isNotificationsEnabled: Bool = true
    @AppStorage("appTheme") private var appTheme: Bool = false
    @AppStorage("isHapticsEnabled") private var isHapticsEnabled: Bool = true

    @State private var showDocumentSheet = false
    @State private var documentTitle = ""

    public init() {}

    public var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("บัญชีและความปลอดภัย")) {
                    Toggle(isOn: $authViewModel.isBiometricEnabled) {
                        Label("เข้าสู่ระบบด้วย Face ID / Touch ID", systemImage: "faceid")
                    }
                    Toggle(isOn: $authViewModel.isRememberMeEnabled) {
                        Label("จดจำการเข้าสู่ระบบ", systemImage: "person.badge.key.fill")
                    }
                }

                Section(header: Text("การแจ้งเตือน")) {
                    Toggle(isOn: $isNotificationsEnabled) {
                        Label("เปิดการแจ้งเตือน", systemImage: "bell.fill")
                    }
                    Toggle(isOn: $isHapticsEnabled) {
                        Label("Haptic Feedback", systemImage: "hand.tap.fill")
                    }
                }

                Section(header: Text("รูปลักษณ์")) {
                    Toggle(isOn: $appTheme) {
                        Label("โหมดมืด", systemImage: "moon.stars.fill")
                    }

                    Picker(selection: $appLanguage) {
                        Text("ภาษาไทย").tag("th")
                        Text("English").tag("en")
                    } label: {
                        Label("ภาษา", systemImage: "globe")
                    }
                }

                Section(header: Text("เกี่ยวกับแอป")) {
                    HStack {
                        Label("เวอร์ชัน", systemImage: "info.circle.fill")
                        Spacer()
                        Text(appVersion)
                            .foregroundColor(SWUTheme.Colors.mutedForeground)
                    }
                    linkRow(icon: "doc.text.fill", title: "นโยบายความเป็นส่วนตัว", sheetTitle: "นโยบายความเป็นส่วนตัว")
                    linkRow(icon: "shield.lefthalf.filled", title: "ข้อกำหนดการใช้งาน", sheetTitle: "ข้อกำหนดการใช้งาน")
                    linkRow(icon: "envelope.fill", title: "ติดต่อฝ่ายสนับสนุน", sheetTitle: "")
                }

                Section {
                    Button(role: .destructive) {
                        Task {
                            await authViewModel.logout()
                            dismiss()
                        }
                    } label: {
                        Label("ออกจากระบบ", systemImage: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(SWUTheme.Colors.destructive)
                    }
                }
            }
            .navigationTitle("ตั้งค่า")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("เสร็จสิ้น") { dismiss() }
                }
            }
            .sheet(isPresented: $showDocumentSheet) {
                NavigationStack {
                    ScrollView {
                        Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.")
                            .padding()
                            .foregroundColor(SWUTheme.Colors.foreground)
                    }
                    .navigationTitle(documentTitle)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("ปิด") { showDocumentSheet = false }
                        }
                    }
                }
                .presentationDetents([.medium, .large])
            }
        }
        .onChange(of: isNotificationsEnabled) { newValue in
            if !newValue {
                NotificationScheduler.shared.cancelAll(prefix: "booking-")
                NotificationScheduler.shared.cancelAll(prefix: "class-")
            } else {
                Task {
                    let center = UNUserNotificationCenter.current()
                    let settings = await center.notificationSettings()
                    if settings.authorizationStatus == .denied {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            await UIApplication.shared.open(url)
                        }
                    }
                }
            }
        }
    }

    private func linkRow(icon: String, title: String, sheetTitle: String) -> some View {
        Button(action: {
            if !sheetTitle.isEmpty {
                documentTitle = sheetTitle
                showDocumentSheet = true
            }
        }) {
            HStack {
                Label(title, systemImage: icon)
                    .foregroundColor(SWUTheme.Colors.foreground)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
            }
        }
    }

    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthViewModel())
}
