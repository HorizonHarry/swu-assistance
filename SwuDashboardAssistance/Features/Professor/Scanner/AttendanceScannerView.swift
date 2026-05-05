import SwiftUI
import AVFoundation

public struct AttendanceScannerView: View {
    @StateObject private var viewModel = AttendanceViewModel()
    @StateObject private var scannerDelegate = QRScannerDelegate()
    @State private var selectedCourseId: String = "1"
    @State private var showManualCheckIn = false
    @State private var manualStudentId = ""
    @State private var lastScannedId: String? = nil
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 0) {
            // Camera Viewfinder Area (Live Camera)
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
                
                // Scanner Overlays
                VStack {
                    Spacer(minLength: 50)
                    
                    Text("สแกน QR Code รหัสนิสิต")
                        .font(SWUTheme.Typography.headline)
                        .foregroundColor(.white)
                        .shadow(radius: 4)
                    
                    Spacer()
                    
                    // Finder overlay
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.8), lineWidth: 3)
                        .frame(width: 160, height: 160)
                        .overlay(
                            Rectangle()
                                .fill(SWUTheme.Colors.Professor.primaryBlue.opacity(0.1))
                        )
                    
                    Spacer()
                    
                    // Manual Check-In Button
                    Button(action: {
                        showManualCheckIn = true
                    }) {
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
            
            // Course Selection & Attendance List (Infinite Scroll Bottom Section)
            VStack(spacing: 0) {
                // Header: Course Selection
                HStack {
                    Text("คลาสเรียน:")
                        .font(SWUTheme.Typography.subheadline)
                        .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                    
                    Picker("เลือกคลาส", selection: $selectedCourseId) {
                        ForEach(viewModel.courses) { course in
                            Text(course.courseCode).tag(course.id)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .accentColor(SWUTheme.Colors.Professor.primaryBlue)
                    
                    Spacer()
                    
                    let recordsCount = viewModel.getRecords(for: selectedCourseId).count
                    HStack(spacing: 4) {
                        Image(systemName: "person.badge.shield.check.fill")
                        Text("\(recordsCount) เช็คชื่อแล้ว")
                    }
                    .font(SWUTheme.Typography.captionBold)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(SWUTheme.Colors.Professor.primaryBlue.opacity(0.1))
                    .foregroundColor(SWUTheme.Colors.Professor.primaryBlue)
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
                .background(SWUTheme.Colors.Professor.cardBackground)
                
                Divider()
                
                // Header: Attendance Info
                HStack {
                    Text("ข้อมูลการเช็คชื่อ")
                        .font(SWUTheme.Typography.headline)
                        .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
                    
                    Spacer()
                    
                    Text("เรียงลำดับรหัส")
                        .font(SWUTheme.Typography.caption)
                        .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
                .background(SWUTheme.Colors.Professor.cardBackground)
                
                // Infinitely Scrollable Content Area
                ScrollView {
                    LazyVStack(spacing: 12) {
                        let records = viewModel.getRecords(for: selectedCourseId)
                        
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
                            // Records List
                            ForEach(records.sorted(by: { $0.studentId < $1.studentId })) { record in
                                ScanRecordRow(record: record)
                                    .transition(.opacity)
                            }
                            
                            // Bottom padding to ensure last item is scrollable above the nav island
                            Color.clear.frame(height: 100)
                        }
                    }
                    .padding()
                }
                .frame(maxWidth: .infinity)
                .background(SWUTheme.Colors.Professor.pageBackground)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(SWUTheme.Colors.Professor.pageBackground)
        }
        .edgesIgnoringSafeArea(.top)
        .onReceive(scannerDelegate.$scannedCode) { code in
            if let code = code, code != lastScannedId {
                handleScannedCode(code)
            }
        }
        .sheet(isPresented: $showManualCheckIn) {
            ManualCheckInSheet(isPresented: $showManualCheckIn, studentId: $manualStudentId) {
                viewModel.checkIn(
                    studentId: manualStudentId,
                    studentName: "Student \(manualStudentId)",
                    courseId: selectedCourseId
                )
                manualStudentId = ""
                showManualCheckIn = false
            }
        }
    }
    
    private func handleScannedCode(_ code: String) {
        // Logic to extract studentId from QR code (assumes code IS the studentId for now)
        // You can add logic here to parse JSON or specific formats if needed
        lastScannedId = code
        
        viewModel.checkIn(
            studentId: code,
            studentName: "Student \(code)", // In real app, fetch name from DB
            courseId: selectedCourseId
        )
        
        // Reset after 3 seconds to allow scanning same code again if needed
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            if lastScannedId == code {
                lastScannedId = nil
                scannerDelegate.scannedCode = nil
            }
        }
    }
}

struct ManualCheckInSheet: View {
    @Binding var isPresented: Bool
    @Binding var studentId: String
    var onConfirm: () -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("ระบุรหัสนิสิตเพื่อเช็คชื่อ")
                    .font(SWUTheme.Typography.body)
                    .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                
                TextField("รหัสนิสิต (เช่น co661010101)", text: $studentId)
                    .padding()
                    .background(SWUTheme.Colors.Professor.pageBackground)
                    .cornerRadius(12)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(SWUTheme.Colors.Professor.cardBorder))
                    .keyboardType(.alphabet)
                
                Button(action: onConfirm) {
                    Text("ยืนยันการเช็คชื่อ")
                        .font(SWUTheme.Typography.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(SWUTheme.Colors.Professor.primaryBlue)
                        .cornerRadius(12)
                }
                .disabled(studentId.count < 5)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Manual Check-in")
            .navigationBarItems(trailing: Button("ยกเลิก") { isPresented = false })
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
