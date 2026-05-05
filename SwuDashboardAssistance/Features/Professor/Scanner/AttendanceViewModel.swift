import Foundation
import SwiftUI
import Combine

@MainActor
public class AttendanceViewModel: ObservableObject {
    @Published public var courses: [CourseSession] = []
    @Published public var attendanceData: [String: [AttendanceRecord]] = [:] // courseSessionId: [Records]
    @Published public var isLoading = false
    
    public init() {
        loadMockData()
    }
    
    private func loadMockData() {
        self.courses = [
            CourseSession(id: "1", courseCode: "SWU101", courseName: "การใช้ชีวิตในมหาวิทยาลัย", room: "ห้องประชุมใหญ่", startTime: Date(), endTime: Date().addingTimeInterval(10800), enrolledStudents: 120),
            CourseSession(id: "2", courseCode: "CS201", courseName: "โครงสร้างข้อมูล", room: "ห้อง 405", startTime: Date(), endTime: Date().addingTimeInterval(10800), enrolledStudents: 45),
            CourseSession(id: "3", courseCode: "IMD311", courseName: "Interactive Design", room: "Studio A", startTime: Date(), endTime: Date().addingTimeInterval(10800), enrolledStudents: 30)
        ]
        
        // Initialize empty lists for each course
        for course in courses {
            attendanceData[course.id] = []
        }
    }
    
    public func getRecords(for courseId: String) -> [AttendanceRecord] {
        return attendanceData[courseId] ?? []
    }
    
    public func checkIn(studentId: String, studentName: String, courseId: String) {
        // Validation logic
        guard let currentRecords = attendanceData[courseId] else { return }
        
        if currentRecords.contains(where: { $0.studentId == studentId }) {
            ToastCenter.shared.error("เช็คชื่อซ้ำ", subtitle: "รหัสนิสิต \(studentId) เช็คชื่อไปแล้ว")
            return
        }
        
        let newRecord = AttendanceRecord(
            courseSessionId: courseId,
            studentId: studentId,
            studentName: studentName,
            timestamp: Date()
        )
        
        // In the future, this is where the API call would happen:
        // try await apiService.submitAttendance(newRecord)
        
        withAnimation {
            attendanceData[courseId]?.append(newRecord)
        }
        
        ToastCenter.shared.success("เช็คชื่อสำเร็จ", subtitle: studentName)
    }
}
