import SwiftUI
import AVFoundation

public struct AttendanceScannerView: View {
    @StateObject private var viewModel = AttendanceViewModel()
    @StateObject private var scannerDelegate = QRScannerDelegate()
    @State private var selectedCourseId: String = "1"
    @State private var selectedDate = Date()
    @State private var showManualCheckIn = false
    @State private var manualStudentId = ""
    @State private var lastScannedId: String? = nil
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 0) {
            viewfinderSection
            
            VStack(spacing: 0) {
                attendanceHeader
                attendanceList
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(SWUTheme.Colors.Professor.pageBackground)
        }
        .edgesIgnoringSafeArea(.top)
        .task {
            // Wait for courses to load, then fetch attendance for the first course
            await viewModel.fetchInitialData()
            if let firstId = viewModel.courses.first?.id {
                selectedCourseId = firstId
                async let roster: Void = viewModel.fetchRoster(for: firstId)
                async let records: Void = viewModel.fetchAttendanceRecords(for: firstId, on: selectedDate)
                _ = await (roster, records)
            }
        }
        .onChange(of: viewModel.courses) { newCourses in
            if selectedCourseId == "1" || !newCourses.contains(where: { $0.id == selectedCourseId }),
               let firstId = newCourses.first?.id {
                selectedCourseId = firstId
            }
        }
        .onChange(of: selectedCourseId) { newId in
            Task {
                // Always re-fetch when course changes — clears old data first
                viewModel.attendanceData[newId] = nil
                await viewModel.fetchRoster(for: newId)
                await viewModel.fetchAttendanceRecords(for: newId, on: selectedDate)
            }
        }
        .onChange(of: selectedDate) { newDate in
            Task {
                // Re-fetch attendance for the newly selected date
                await viewModel.fetchAttendanceRecords(for: selectedCourseId, on: newDate)
            }
        }
        .onReceive(scannerDelegate.$scannedCode) { code in
            if let code = code, code != lastScannedId {
                handleScannedCode(code)
            }
        }
        .sheet(isPresented: $showManualCheckIn) {
            // Re-fetch after manual check-in sheet closes to confirm DB state
            Task {
                await viewModel.fetchAttendanceRecords(for: selectedCourseId, on: selectedDate)
            }
        } content: {
            ManualCheckInSheet(viewModel: viewModel, selectedCourseId: selectedCourseId, selectedDate: selectedDate, isPresented: $showManualCheckIn)
        }
    }
    
    private var viewfinderSection: some View {
        ZStack {
            if scannerDelegate.isCameraAvailable {
                CameraPreview(scannerDelegate: scannerDelegate)
                    .frame(height: 320)
            } else {
                Rectangle()
                    .fill(Color.black)
                    .frame(height: 320)
                    .overlay(
                        VStack(spacing: 12) {
                            Image(systemName: "camera.fill.badge.exclamationmark")
                                .font(.system(size: 40))
                                .foregroundColor(.white.opacity(0.6))
                            Text("No camera detected")
                                .font(SWUTheme.Typography.caption)
                                .foregroundColor(.white.opacity(0.6))
                        }
                    )
            }
            
            VStack {
                Spacer(minLength: 50)
                Text("สแกน QR Code รหัสนิสิต")
                    .font(SWUTheme.Typography.headline)
                    .foregroundColor(.white)
                    .shadow(radius: 4)
                Spacer()
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.8), lineWidth: 3)
                    .frame(width: 160, height: 160)
                    .overlay(Rectangle().fill(SWUTheme.Colors.Professor.primaryBlue.opacity(0.1)))
                Spacer()
                Button(action: { showManualCheckIn = true }) {
                    HStack {
                        Image(systemName: "keyboard.fill")
                        Text("เช็คชื่อแบบระบุรหัส (Manual)")
                    }
                    .font(SWUTheme.Typography.subheadline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(SWUTheme.Colors.Professor.primaryBlue.opacity(0.8))
                    .cornerRadius(20)
                }
                .padding(.bottom, 30)
            }
        }
        .frame(height: 320)
    }
    
    private var attendanceHeader: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("คลาสเรียน").font(SWUTheme.Typography.captionBold).foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                    coursePickerMenu
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("วันที่สอน").font(SWUTheme.Typography.captionBold).foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                    DatePicker("", selection: $selectedDate, displayedComponents: .date)
                        .labelsHidden()
                        .accentColor(SWUTheme.Colors.Professor.primaryBlue)
                }
            }
            .padding(.horizontal).padding(.vertical, 12).background(SWUTheme.Colors.Professor.cardBackground)
            
            Divider()
            
            HStack {
                let recordsCount = viewModel.attendanceData[selectedCourseId]?.count ?? 0
                HStack(spacing: 4) {
                    Image(systemName: "person.badge.shield.check.fill")
                    Text("\(recordsCount) เช็คชื่อแล้ว")
                }
                .font(SWUTheme.Typography.captionBold)
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(SWUTheme.Colors.Professor.primaryBlue.opacity(0.1))
                .foregroundColor(SWUTheme.Colors.Professor.primaryBlue)
                .cornerRadius(12)
                Spacer()
                Text("ข้อมูลการเช็คชื่อ").font(SWUTheme.Typography.headline).foregroundColor(SWUTheme.Colors.Professor.textPrimary)
                Spacer()
                Text("เรียงลำดับรหัส").font(SWUTheme.Typography.caption).foregroundColor(SWUTheme.Colors.Professor.textSecondary)
            }
            .padding(.horizontal).padding(.vertical, 12).background(SWUTheme.Colors.Professor.cardBackground)
        }
    }
    
    private var attendanceList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                let records = viewModel.attendanceData[selectedCourseId] ?? []
                
                if records.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "qrcode.viewfinder")
                            .font(.system(size: 60))
                            .foregroundColor(SWUTheme.Colors.Professor.textSecondary.opacity(0.3))
                        Text("ยังไม่มีข้อมูลการสแกนในวิชานี้")
                            .font(SWUTheme.Typography.subheadline)
                            .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 120)
                } else {
                    ForEach(records.sorted(by: { $0.studentId < $1.studentId })) { record in
                        ScanRecordRow(record: record)
                            .transition(.opacity)
                    }
                    Color.clear.frame(height: 100)
                }
            }
            .padding()
        }
    }
    
    private var coursePickerMenu: some View {
        Menu {
            ForEach(viewModel.courses) { course in
                Button(action: {
                    selectedCourseId = course.id
                }) {
                    HStack {
                        Text(course.courseCode)
                        if selectedCourseId == course.id {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack {
                Text(selectedCourseCode)
                    .font(SWUTheme.Typography.headline)
                    .foregroundColor(SWUTheme.Colors.Professor.primaryBlue)
                
                Image(systemName: "chevron.up.down")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(SWUTheme.Colors.Professor.primaryBlue)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(SWUTheme.Colors.Professor.primaryBlue.opacity(0.1))
            .cornerRadius(10)
        }
    }
    
    private var selectedCourseCode: String {
        if viewModel.isLoading { return "กำลังโหลด..." }
        if let course = viewModel.courses.first(where: { $0.id == selectedCourseId }) {
            return course.courseCode
        }
        return "เลือกคลาส"
    }
    
    private func handleScannedCode(_ code: String) {
        lastScannedId = code
        
        // Find name if possible
        let name = viewModel.roster[selectedCourseId]?.first(where: { $0.studentId == code })?.name ?? "Student \(code)"
        
        viewModel.checkIn(
            studentId: code,
            studentName: name,
            courseId: selectedCourseId,
            date: selectedDate
        )
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            if lastScannedId == code {
                lastScannedId = nil
                scannerDelegate.scannedCode = nil
            }
        }
    }
}

struct ManualCheckInSheet: View {
    @ObservedObject var viewModel: AttendanceViewModel
    let selectedCourseId: String
    let selectedDate: Date
    @Binding var isPresented: Bool
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("ค้นหาชื่อ หรือ รหัสนิสิต", text: $searchText)
                }
                .padding()
                .background(SWUTheme.Colors.Professor.pageBackground)
                .cornerRadius(12)
                .padding()
                
                if viewModel.isLoadingRoster {
                    Spacer()
                    ProgressView("กำลังโหลดรายชื่อ...")
                    Spacer()
                } else {
                    let pending = viewModel.getPendingStudents(for: selectedCourseId).filter { student in
                        searchText.isEmpty || 
                        student.name.localizedCaseInsensitiveContains(searchText) || 
                        student.studentId.localizedCaseInsensitiveContains(searchText)
                    }
                    
                    if pending.isEmpty {
                        VStack(spacing: 12) {
                            Spacer()
                            Image(systemName: "person.fill.checkmark")
                                .font(.system(size: 40))
                                .foregroundColor(SWUTheme.Colors.success)
                            Text(searchText.isEmpty ? "นิสิตทุกคนเช็คชื่อครบแล้ว" : "ไม่พบรายชื่อที่ค้นหา")
                                .font(SWUTheme.Typography.headline)
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                    } else {
                        List {
                            ForEach(pending) { student in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(student.name)
                                            .font(SWUTheme.Typography.headline)
                                        Text(student.studentId)
                                            .font(SWUTheme.Typography.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Button(action: {
                                        viewModel.checkIn(
                                            studentId: student.studentId,
                                            studentName: student.name,
                                            courseId: selectedCourseId,
                                            date: selectedDate
                                        )
                                    }) {
                                        Text("เช็คชื่อ")
                                            .font(SWUTheme.Typography.captionBold)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(SWUTheme.Colors.Professor.primaryBlue)
                                            .cornerRadius(8)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .listStyle(PlainListStyle())
                    }
                }
            }
            .navigationTitle("เช็คชื่อด้วยมือ")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("เสร็จสิ้น") { isPresented = false })
        }
        .task {
            await viewModel.fetchRoster(for: selectedCourseId)
        }
    }
}

struct ScanRecordRow: View {
    let record: AttendanceRecord
    
    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: record.timestamp)
    }
    
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(SWUTheme.Colors.success)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(record.studentName)
                    .font(SWUTheme.Typography.subheadline)
                    .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
                Text(record.studentId)
                    .font(SWUTheme.Typography.caption)
                    .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
            }
            
            Spacer()
            
            Text(timeString)
                .font(SWUTheme.Typography.caption)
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
