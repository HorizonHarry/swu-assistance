import SwiftUI

public struct ClassRosterView: View {
    let course: CourseSession
    @State private var searchText = ""
    @State private var showBroadcastSheet = false
    @State private var broadcastMessage = ""
    @StateObject private var viewModel: ClassRosterViewModel
    
    public init(course: CourseSession) {
        self.course = course
        _viewModel = StateObject(wrappedValue: ClassRosterViewModel(courseId: course.id))
    }
    
    var filteredStudents: [StudentProfile] {
        if searchText.isEmpty {
            return viewModel.students
        } else {
            return viewModel.students.filter { $0.name.localizedCaseInsensitiveContains(searchText) || $0.studentId.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // Action Bar
            HStack {
                TextField("ค้นหานิสิต", text: $searchText)
                    .padding(8)
                    .background(SWUTheme.Colors.Professor.pageBackground)
                    .cornerRadius(8)
                
                Button(action: {
                    showBroadcastSheet = true
                }) {
                    Image(systemName: "megaphone.fill")
                        .foregroundColor(.white)
                        .padding(10)
                        .background(SWUTheme.Colors.Professor.primaryBlue)
                        .cornerRadius(8)
                }
            }
            .padding()
            .background(SWUTheme.Colors.Professor.cardBackground)
            
            Divider()
            
            // Student List
            if viewModel.isLoading {
                VStack {
                    Spacer()
                    ProgressView("กำลังโหลดรายชื่อ...")
                    Spacer()
                }
            } else if viewModel.students.isEmpty {
                VStack(spacing: 12) {
                    Spacer()
                    Image(systemName: "person.2.slash")
                        .font(.system(size: 40))
                        .foregroundColor(.secondary)
                    Text("ไม่มีนิสิตลงทะเบียนในวิชานี้")
                        .font(SWUTheme.Typography.headline)
                        .foregroundColor(.secondary)
                    Spacer()
                }
            } else {
                List {
                    ForEach(filteredStudents, id: \.studentId) { student in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(student.name)
                                    .font(SWUTheme.Typography.headline)
                                    .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
                                Text(student.studentId)
                                    .font(SWUTheme.Typography.caption)
                                    .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                            }
                            Spacer()
                            // Major/Department badge
                            Text(student.major)
                                .font(SWUTheme.Typography.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(SWUTheme.Colors.Professor.cardAccent)
                                .cornerRadius(4)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(PlainListStyle())
            }
        }
        .background(SWUTheme.Colors.Professor.pageBackground.edgesIgnoringSafeArea(.all))
        .navigationTitle(course.courseCode)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    Task { await viewModel.fetchRoster() }
                }) {
                    Image(systemName: "arrow.clockwise")
                }
            }
        }
        .task {
            await viewModel.fetchRoster()
        }
        .sheet(isPresented: $showBroadcastSheet) {
            BroadcastSheet(course: course, message: $broadcastMessage, isPresented: $showBroadcastSheet)
        }
    }
}

struct BroadcastSheet: View {
    let course: CourseSession
    @Binding var message: String
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: SWUTheme.Spacing.md) {
                Text("ส่งข้อความแจ้งเตือนไปยังนิสิตทั้งหมดในคลาส \(course.courseCode)")
                    .font(SWUTheme.Typography.body)
                    .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                
                TextEditor(text: $message)
                    .padding(4)
                    .frame(height: 150)
                    .background(SWUTheme.Colors.Professor.pageBackground)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(SWUTheme.Colors.Professor.cardBorder, lineWidth: 1)
                    )
                
                Spacer()
                
                Button(action: {
                    // Trigger Broadcast
                    ToastCenter.shared.success("ส่งข้อความสำเร็จ", subtitle: "แจ้งเตือนถูกส่งไปยังนิสิต \(course.enrolledStudents) คน")
                    isPresented = false
                    message = ""
                }) {
                    Text("ส่งข้อความ (Broadcast)")
                        .font(SWUTheme.Typography.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(SWUTheme.Colors.Professor.primaryBlue)
                        .cornerRadius(SWUTheme.Layout.radius)
                }
            }
            .padding()
            .navigationTitle("ประกาศคลาสเรียน")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("ยกเลิก") {
                isPresented = false
            })
        }
    }
}
