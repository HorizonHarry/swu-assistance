import SwiftUI

public struct ProfessorClassesView: View {
    @State private var searchText = ""
    
    // Mock classes data
    let classes: [CourseSession] = [
        CourseSession(courseCode: "SWU101", courseName: "การใช้ชีวิตในมหาวิทยาลัย", room: "ห้องประชุมใหญ่", startTime: Date(), endTime: Date().addingTimeInterval(10800), enrolledStudents: 120),
        CourseSession(courseCode: "CS201", courseName: "โครงสร้างข้อมูล", room: "ห้อง 405", startTime: Date().addingTimeInterval(86400), endTime: Date().addingTimeInterval(86400 + 10800), enrolledStudents: 45),
        CourseSession(courseCode: "IMD311", courseName: "Interactive Design", room: "Studio A", startTime: Date().addingTimeInterval(172800), endTime: Date().addingTimeInterval(172800 + 7200), enrolledStudents: 30)
    ]
    
    var filteredClasses: [CourseSession] {
        if searchText.isEmpty {
            return classes
        } else {
            return classes.filter { $0.courseCode.localizedCaseInsensitiveContains(searchText) || $0.courseName.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: SWUTheme.Spacing.md) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                        TextField("ค้นหารหัสวิชา หรือชื่อวิชา", text: $searchText)
                            .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
                    }
                    .padding()
                    .background(SWUTheme.Colors.Professor.cardBackground)
                    .cornerRadius(SWUTheme.Layout.radius)
                    .overlay(
                        RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                            .stroke(SWUTheme.Colors.Professor.cardBorder, lineWidth: 1)
                    )
                    .padding(.horizontal, SWUTheme.Spacing.md)
                    
                    // List of Classes
                    LazyVStack(spacing: SWUTheme.Spacing.md) {
                        ForEach(filteredClasses) { course in
                            NavigationLink(destination: ClassRosterView(course: course)) {
                                ClassListItem(course: course)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, SWUTheme.Spacing.md)
                }
                .padding(.vertical, SWUTheme.Spacing.md)
                
                Spacer(minLength: 120)
            }
            .background(SWUTheme.Colors.Professor.pageBackground.edgesIgnoringSafeArea(.all))
            .navigationTitle("รายวิชาที่สอน")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct ClassListItem: View {
    let course: CourseSession
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(course.courseCode)
                        .font(SWUTheme.Typography.captionBold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(SWUTheme.Colors.Professor.cardAccent)
                        .foregroundColor(SWUTheme.Colors.Professor.primaryBlue)
                        .cornerRadius(20)
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 10))
                        Text("\(course.enrolledStudents)")
                            .font(SWUTheme.Typography.caption)
                    }
                    .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                }
                
                Text(course.courseName)
                    .font(SWUTheme.Typography.headline)
                    .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
            }
            
            Image(systemName: "chevron.right")
                .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
        }
        .padding()
        .background(SWUTheme.Colors.Professor.cardBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(SWUTheme.Colors.Professor.cardBorder, lineWidth: 1)
        )
    }
}
