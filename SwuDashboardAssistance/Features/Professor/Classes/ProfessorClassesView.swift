import SwiftUI

public struct ProfessorClassesView: View {
    @State private var searchText = ""
    @StateObject private var viewModel = ProfessorClassesViewModel()
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: SWUTheme.Spacing.md) {
                    if let error = viewModel.errorMessage {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.orange)
                            Text("ไม่สามารถโหลดข้อมูลได้")
                                .font(SWUTheme.Typography.headline)
                            Text(error)
                                .font(SWUTheme.Typography.caption)
                                .multilineTextAlignment(.center)
                                .foregroundColor(.secondary)
                            Button("ลองใหม่อีกครั้ง") {
                                Task { await viewModel.fetchCourses() }
                            }
                            .buttonStyle(.bordered)
                        }
                        .padding()
                    } else if !viewModel.isLoading && viewModel.courses.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "tray")
                                .font(.system(size: 40))
                                .foregroundColor(.secondary)
                            Text("ไม่พบรายวิชาที่สอน")
                                .font(SWUTheme.Typography.headline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 100)
                    }
                    
                    // List of Classes
                    LazyVStack(spacing: SWUTheme.Spacing.md) {
                        let filteredClasses = viewModel.courses.filter { course in
                            searchText.isEmpty || 
                            course.courseCode.localizedCaseInsensitiveContains(searchText) || 
                            course.courseName.localizedCaseInsensitiveContains(searchText)
                        }
                        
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
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task { await viewModel.fetchCourses() }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .task {
                print("DEBUG: ProfessorClassesView task started")
                await viewModel.fetchCourses()
            }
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
                    
                    HStack(spacing: 8) {
                        if let attended = course.attendedToday {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 10))
                                Text("\(attended)")
                                    .font(SWUTheme.Typography.captionBold)
                            }
                            .foregroundColor(SWUTheme.Colors.success)
                        }
                        
                        HStack(spacing: 4) {
                            Image(systemName: "person.2.fill")
                                .font(.system(size: 10))
                            Text("\(course.enrolledStudents)")
                                .font(SWUTheme.Typography.caption)
                        }
                        .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                    }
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
