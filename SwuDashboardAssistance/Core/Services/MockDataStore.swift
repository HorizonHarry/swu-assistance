import Foundation
import SwiftUI

public class MockDataStore: SWUDataServiceProtocol {

    private let failureRate: Double
    
    // In-memory state for mutations
    private static var myBookings: [Booking] = []
    private static var myApplications: [Application] = []
    private static var favoriteOpportunities: Set<UUID> = []
    private static var notifications: [AppNotification] = [
        AppNotification(title: "ยินดีต้อนรับสู่ SWU Connect", body: "ทดลองใช้งานแอปพลิเคชันรูปแบบใหม่", category: .system, createdAt: Date().addingTimeInterval(-86400)),
        AppNotification(title: "ห้องสมุดปรับเวลาเปิด-ปิด", body: "ห้องสมุดกลางเปิดถึง 20:00 น. ในช่วงสอบ", category: .announcement, createdAt: Date().addingTimeInterval(-3600))
    ]

    public init(failureRate: Double = 0.05) {
        self.failureRate = failureRate
    }
    
    // Helper to simulate network latency and random errors
    private func simulateNetwork() async throws {
        // Random latency between 300ms and 1200ms
        let nanoseconds = UInt64.random(in: 300_000_000...1_200_000_000)
        try await Task.sleep(nanoseconds: nanoseconds)
        
        // Random failure
        if Double.random(in: 0...1) < failureRate {
            throw SWUAPIError.serverError(500)
        }
    }

    public func fetchFacilities(page: Int, pageSize: Int, filter: String?) async throws -> [Facility] {
        try await simulateNetwork()
        let all = [
            Facility(name: "SWU Fitness Center", campus: "Ongkharak", category: "Sport", description: "ฟิตเนสครบวงจร พร้อมสระว่ายน้ำและสนามบาสเกตบอล", location: "อาคารกีฬา 1", density: 40, isFree: true, isBookable: false, latitude: 14.1166, longitude: 100.9846),
            Facility(name: "Central Library Floor 3", campus: "Prasarnmit", category: "Academic", description: "พื้นที่อ่านหนังสือและค้นคว้าหลัก โซนเงียบ", location: "อาคาร 400 ล้าน", density: 85, isFree: true, isBookable: true, latitude: 13.7455, longitude: 100.5645),
            Facility(name: "Central Library Study Room 1-5", campus: "Prasarnmit", category: "Academic", description: "ห้องค้นคว้ากลุ่ม (Group Study Room) พร้อมจอภาพ", location: "อาคาร 400 ล้าน ชั้น 4", density: 10, isFree: true, isBookable: true, latitude: 13.7455, longitude: 100.5645),
            Facility(name: "COSCI Common Space", campus: "Prasarnmit", category: "Collaboration", description: "ที่นั่งทำงานสำหรับนิสิตคณะนวัตกรรมฯ เปิด 24 ชม. ช่วงสอบ", location: "ตึกนวัตกรรมฯ (อาคาร 15) ชั้น 2", density: 75, isFree: true, isBookable: false, latitude: 13.7441, longitude: 100.5630),
            Facility(name: "COSCI Studio A", campus: "Prasarnmit", category: "Studio", description: "สตูดิโอถ่ายภาพและวิดีโอ พร้อมไฟและฉาก Green Screen", location: "ตึกนวัตกรรมฯ (อาคาร 15) ชั้น 5", density: 0, isFree: false, isBookable: true, latitude: 13.7441, longitude: 100.5630),
            Facility(name: "Innovation Building Lobby", campus: "Prasarnmit", category: "Co-working", description: "พื้นที่ทำงานส่วนกลาง พบปะพูดคุย", location: "อาคารนวัตกรรม ศ.ดร.สาโรช บัวศรี ชั้น 1", density: 60, isFree: true, isBookable: true, latitude: 13.7443, longitude: 100.5635),
            Facility(name: "Fine Arts Plaza", campus: "Prasarnmit", category: "Creative Space", description: "ลานพักผ่อนและพื้นที่สร้างสรรค์ มีดนตรีสดบ่อยครั้ง", location: "คณะศิลปกรรมศาสตร์", density: 30, isFree: true, isBookable: false, latitude: 13.7448, longitude: 100.5638),
            Facility(name: "Engineering Maker Lab", campus: "Ongkharak", category: "Lab", description: "ห้องแล็บ 3D Print, CNC, Electronics", location: "อาคารวิศวกรรมศาสตร์ ชั้น 2", density: 55, isFree: true, isBookable: true, latitude: 14.1170, longitude: 100.9840),
            Facility(name: "Medical Simulation Center", campus: "Ongkharak", category: "Lab", description: "ห้องจำลองการทำหัตถการทางการแพทย์", location: "คณะแพทยศาสตร์ อาคาร 15 ชั้น 5", density: 70, isFree: true, isBookable: true, latitude: 14.1180, longitude: 100.9850),
            Facility(name: "Student Union Hall", campus: "Prasarnmit", category: "Activity", description: "ห้องประชุมสำหรับกิจกรรมนิสิต 200 ที่นั่ง", location: "อาคารกิจกรรมนิสิต ชั้น 3", density: 25, isFree: true, isBookable: true, latitude: 13.7446, longitude: 100.5642),
            Facility(name: "Ongkharak Library", campus: "Ongkharak", category: "Academic", description: "ห้องสมุดวิทยาเขตองครักษ์ ศูนย์การเรียนรู้ครบวงจร", location: "อาคารสำนักหอสมุด", density: 50, isFree: true, isBookable: true, latitude: 14.1175, longitude: 100.9845),
            Facility(name: "Food Court Central", campus: "Prasarnmit", category: "Dining", description: "โรงอาหารกลางวิทยาเขต (เปิดจันทร์-ศุกร์)", location: "อาคารโรงอาหารกลาง", density: 92, isFree: true, isBookable: false, latitude: 13.7450, longitude: 100.5640),
            Facility(name: "Prasarnmit Basketball Court", campus: "Prasarnmit", category: "Sport", description: "สนามบาสเกตบอลกลางแจ้ง เปิดไฟถึง 20:00 น.", location: "ข้างอาคาร 400 ล้าน", density: 60, isFree: true, isBookable: false, latitude: 13.7451, longitude: 100.5650),
            Facility(name: "Computer Lab 3 (Mac)", campus: "Prasarnmit", category: "Lab", description: "ห้องปฏิบัติการคอมพิวเตอร์ Mac สำหรับงานออกแบบ", location: "อาคารคอมพิวเตอร์ ชั้น 3", density: 80, isFree: true, isBookable: true, latitude: 13.7440, longitude: 100.5620)
        ]

        let filtered = filter != nil ? all.filter { $0.campus == filter } : all
        return filtered
    }

    public func fetchOpportunities(page: Int, pageSize: Int) async throws -> [Opportunity] {
        try await simulateNetwork()
        let now = Date()
        return [
            Opportunity(title: "โครงการแลกเปลี่ยน Juniata College", subtitle: "สหรัฐอเมริกา · 1 ภาคเรียน", type: "Exchange", tags: ["Exchange", "Scholarship", "USA"], deadline: now.addingTimeInterval(86400 * 3), requiredGPA: 3.0),
            Opportunity(title: "SWU x Waseda Summer Program", subtitle: "ญี่ปุ่น · 4 สัปดาห์", type: "Exchange", tags: ["Exchange", "Japan", "Summer"], deadline: now.addingTimeInterval(86400 * 14), requiredGPA: 2.75),
            Opportunity(title: "Startup Incubation by SWU", subtitle: "สร้างนวัตกรรมใหม่ พร้อมเงินทุน 50,000 บาท", type: "Activity", tags: ["Tech", "Business", "Grant"], deadline: now.addingTimeInterval(86400 * 10), requiredGPA: nil),
            Opportunity(title: "ทุนการศึกษาเรียนดีประพฤติดี", subtitle: "ทุน 30,000 บาท จำนวน 50 ทุน", type: "Scholarship", tags: ["Scholarship", "Merit"], deadline: now.addingTimeInterval(86400 * 7), requiredGPA: 3.50),
            Opportunity(title: "Google Student Developer Program", subtitle: "ฝึกงาน 3 เดือน ที่ Google Bangkok", type: "Internship", tags: ["Tech", "Internship"], deadline: now.addingTimeInterval(86400 * 20), requiredGPA: 3.25),
            Opportunity(title: "SWU Hackathon 2026", subtitle: "แข่ง 48 ชม. ชิงเงินรางวัล 100,000 บาท", type: "Competition", tags: ["Hackathon", "Tech"], deadline: now.addingTimeInterval(86400 * 30), requiredGPA: nil),
            Opportunity(title: "Creative Content Workshop", subtitle: "โดย SWU COSCI", type: "Activity", tags: ["Creative", "Workshop"], deadline: now.addingTimeInterval(86400 * 45), requiredGPA: nil),
            Opportunity(title: "Medical Student Research Fund", subtitle: "ทุนวิจัย 20,000 บาท", type: "Scholarship", tags: ["Research", "Medical"], deadline: now.addingTimeInterval(86400 * 60), requiredGPA: 3.25)
        ]
    }

    public func fetchUserStat(faculty: String) async throws -> UserStat {
        try await simulateNetwork()
        let isEngineering = faculty.contains("Engineering")
        let isMedicine = faculty.contains("Medicine")
        
        let metrics: [DashboardMetric]
        if isEngineering {
            metrics = [
                DashboardMetric(label: "Coding", value: "12h", sub: "สัปดาห์นี้", color: .blue),
                DashboardMetric(label: "Lab", value: "8h", sub: "วันนี้", color: .orange),
                DashboardMetric(label: "Projects", value: "3", sub: "Active", color: .purple)
            ]
        } else if isMedicine {
            metrics = [
                DashboardMetric(label: "Reading", value: "450p", sub: "วันนี้", color: .red),
                DashboardMetric(label: "Clinic", value: "12h", sub: "เวรล่าสุด", color: .green),
                DashboardMetric(label: "Rounds", value: "5", sub: "คนไข้", color: .blue)
            ]
        } else {
            metrics = [
                DashboardMetric(label: "Study", value: "0h", sub: "ยังไม่ได้เริ่ม", color: .red),
                DashboardMetric(label: "Design", value: "0", sub: "Artboards", color: .orange),
                DashboardMetric(label: "Social", value: "1", sub: "คน", color: .green)
            ]
        }
        
        let isSiwakorn = faculty.contains("Social Communication Innovation")
        
        return UserStat(
            tuitionPaid: 156_000,
            tuitionReturn: isSiwakorn ? 0 : 106_000,
            roiPercent: isSiwakorn ? 0.0 : 0.68,
            gpax: isSiwakorn ? 3.67 : 3.45,
            gpaxTopPercent: 15,
            creditsEarned: isSiwakorn ? 0 : 96,
            creditsTotal: 133,
            activityRings: isSiwakorn ? [0.1, 0.0, 0.0] : [0.72, 0.58, 0.85],
            trendVsAvg: isSiwakorn ? -0.05 : 0.12,
            studyHoursWeek: isSiwakorn ? 0.0 : 28.4,
            studyStreakDays: isSiwakorn ? 0 : 5,
            studyTodayIndex: 3,
            studyDays: isSiwakorn ? [0, 0, 0, 0, 0, 0, 0] : [0.55, 0.72, 0.38, 0.85, 0.62, 0.28, 0.45],
            skillsEarned: isSiwakorn ? 0 : 24,
            skillsTotal: 35,
            campusAccessData: isSiwakorn ? Array(repeating: 0, count: 35) : [
                0, 1, 0, 2, 3, 0, 0,
                1, 0, 0, 1, 2, 0, 1,
                0, 0, 3, 2, 1, 0, 0,
                1, 1, 2, 0, 0, 3, 0,
                0, 0, 1, 2, 0, 0, 0
            ],
            metrics: metrics
        )
    }

    public func fetchStudentProfile(studentId: String) async throws -> StudentProfile {
        try await simulateNetwork()
        if let student = try? await StudentRepository().findStudent(by: studentId) {
            return student.profile
        }
        return StudentProfile(studentId: studentId, name: "Student", faculty: "COSCI", major: "IDM")
    }

    public func fetchDailySchedule(faculty: String) async throws -> [DailyScheduleItem] {
        try await simulateNetwork()

        let date = Date()
        let weekday = Calendar.current.component(.weekday, from: date)
        
        let calendar = Calendar.current
        func makeDate(hour: Int, minute: Int) -> Date? {
            return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: date)
        }

        // 1 = Sun, 2 = Mon, 3 = Tue, 4 = Wed, 5 = Thu, 6 = Fri, 7 = Sat
        switch weekday {
        case 2: // Monday
            return [
                DailyScheduleItem(title: "Interaction Design", subtitle: "09:30 – 12:30 | ตึกนวัตกรรม ชั้น 5", tag: "DONE", accent: .indigo, startDate: makeDate(hour: 9, minute: 30), endDate: makeDate(hour: 12, minute: 30)),
                DailyScheduleItem(title: "Digital Marketing", subtitle: "13:30 – 16:30 | อาคาร 400 ล้าน ชั้น 2", tag: "LIVE", accent: .amber, startDate: makeDate(hour: 13, minute: 30), endDate: makeDate(hour: 16, minute: 30))
            ]
        case 3: // Tuesday
            return [
                DailyScheduleItem(title: "Mobile App Dev", subtitle: "09:30 – 12:00 | อาคาร 14", tag: "NEXT", accent: .amber, startDate: makeDate(hour: 9, minute: 30), endDate: makeDate(hour: 12, minute: 0)),
                DailyScheduleItem(title: "Data Structures", subtitle: "13:00 – 15:00 | ห้องคอมพิวเตอร์ 3", tag: "NEXT", accent: .indigo, startDate: makeDate(hour: 13, minute: 0), endDate: makeDate(hour: 15, minute: 0))
            ]
        case 4: // Wednesday
            return [
                DailyScheduleItem(title: "User Experience Research", subtitle: "09:30 – 12:00 | Lab 2", tag: "DONE", accent: .emerald, startDate: makeDate(hour: 9, minute: 30), endDate: makeDate(hour: 12, minute: 0)),
                DailyScheduleItem(title: "Software Engineering", subtitle: "13:30 – 17:00 | อาคาร 14", tag: "LIVE", accent: .red, startDate: makeDate(hour: 13, minute: 30), endDate: makeDate(hour: 17, minute: 0))
            ]
        case 5: // Thursday
            return [
                DailyScheduleItem(title: "SWU University Life", subtitle: "08:30 – 11:30 | หอประชุมใหญ่", tag: "DONE", accent: .emerald, startDate: makeDate(hour: 8, minute: 30), endDate: makeDate(hour: 11, minute: 30)),
                DailyScheduleItem(title: "Web Technologies", subtitle: "13:00 – 16:00 | ตึกนวัตกรรม ชั้น 3", tag: "NEXT", accent: .indigo, startDate: makeDate(hour: 13, minute: 0), endDate: makeDate(hour: 16, minute: 0))
            ]
        case 6: // Friday
            return [
                DailyScheduleItem(title: "Creative Content Studio", subtitle: "09:30 – 16:30 | Studio A", tag: "LIVE", accent: .indigo, startDate: makeDate(hour: 9, minute: 30), endDate: makeDate(hour: 16, minute: 30))
            ]
        default: // Weekend
            return [
                DailyScheduleItem(title: "Self Study", subtitle: "10:00 – 15:00 | Central Library", tag: "NEXT", accent: .amber, startDate: makeDate(hour: 10, minute: 0), endDate: makeDate(hour: 15, minute: 0))
            ]
        }
    }

    // MARK: - Spaces / Bookings
    
    public func bookFacility(id: UUID, slot: BookingSlot) async throws -> Booking {
        try await simulateNetwork()
        let booking = Booking(facilityId: id, facilityName: "Facility", slot: slot)
        MockDataStore.myBookings.append(booking)
        
        let notif = AppNotification(title: "จองห้องสำเร็จ", body: "คุณได้จองห้องเรียบร้อยแล้ว", category: .booking)
        MockDataStore.notifications.insert(notif, at: 0)
        
        return booking
    }
    
    public func cancelBooking(id: UUID) async throws {
        try await simulateNetwork()
        MockDataStore.myBookings.removeAll { $0.id == id }
    }
    
    public func fetchMyBookings() async throws -> [Booking] {
        try await simulateNetwork()
        return MockDataStore.myBookings
    }
    
    // MARK: - Opportunities
    
    public func applyToOpportunity(id: UUID) async throws -> ApplicationStatus {
        try await simulateNetwork()
        let newApp = Application(opportunityId: id, opportunityTitle: "Opportunity \(id.uuidString.prefix(4))", status: .pending)
        MockDataStore.myApplications.append(newApp)
        return newApp.status
    }
    
    public func fetchMyApplications() async throws -> [Application] {
        try await simulateNetwork()
        return MockDataStore.myApplications
    }
    
    public func toggleFavoriteOpportunity(id: UUID) async throws -> Bool {
        try await simulateNetwork()
        if MockDataStore.favoriteOpportunities.contains(id) {
            MockDataStore.favoriteOpportunities.remove(id)
            return false
        } else {
            MockDataStore.favoriteOpportunities.insert(id)
            return true
        }
    }
    
    public func fetchFavorites() async throws -> [Opportunity] {
        try await simulateNetwork()
        guard !MockDataStore.favoriteOpportunities.isEmpty else { return [] }
        let all = try await fetchOpportunities(page: 1, pageSize: 100)
        return all.filter { MockDataStore.favoriteOpportunities.contains($0.id) }
    }
    
    // MARK: - Notifications & Announcements
    
    public func fetchNotifications() async throws -> [AppNotification] {
        try await simulateNetwork()
        return MockDataStore.notifications
    }
    
    public func markNotificationRead(id: UUID) async throws {
        try await simulateNetwork()
        if let index = MockDataStore.notifications.firstIndex(where: { $0.id == id }) {
            MockDataStore.notifications[index].isRead = true
        }
    }
    
    public func fetchAnnouncements() async throws -> [Announcement] {
        try await simulateNetwork()
        return [
            Announcement(title: "ลงทะเบียนเรียนภาค 1/2569", message: "เปิดระบบลงทะเบียนตั้งแต่วันที่ 1 พฤษภาคม 2569", date: Date()),
            Announcement(title: "SWU Market Fair", message: "พบกับร้านค้านิสิตและอาหารอร่อย ณ ลานสวศ. ทุกวันพุธ", date: Date().addingTimeInterval(-86400)),
            Announcement(title: "ปรับปรุงระบบเครือข่าย", message: "อินเทอร์เน็ตอาจขัดข้องในวันที่ 10 พ.ค. เวลา 00:00 - 04:00 น.", date: Date().addingTimeInterval(-172800))
        ]
    }
}
