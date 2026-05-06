import SwiftUI
import PhotosUI

public struct IdentityView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = IdentityViewModel()
    @State private var showingNFCSimulation = false
    @State private var nfcSuccess = false
    @State private var showLogoutAlert = false
    @State private var showSettings = false
    @State private var showQRSheet = false
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                if let profile = authViewModel.currentStudent {
                    header(profile: profile)

                    StudentCardView(profile: profile)
                        .padding(.top, 4)

                    Text("Tap card to flip")
                        .font(.caption)
                        .foregroundColor(SWUTheme.Colors.mutedForeground)

                    quickActions(profile: profile)

                    infoSection(profile: profile)

                    bookingsSection

                    applicationsSection
                    
                    attendanceSection

                    favoritesSection

                    logoutButton
                } else {
                    Text("No profile found.")
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
            }
            .padding(.top, 10)
            .padding(.bottom, 110)
            .padding(.horizontal, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .withAmbientBackground()
        .task {
            await viewModel.loadAll(studentId: authViewModel.currentStudent?.studentId)
        }
        .refreshable {
            await viewModel.loadAll(studentId: authViewModel.currentStudent?.studentId)
        }
        .alert("ออกจากระบบ?", isPresented: $showLogoutAlert) {
            Button("ยกเลิก", role: .cancel) {}
            Button("ออกจากระบบ", role: .destructive) {
                Task { await authViewModel.logout() }
            }
        } message: {
            Text("คุณจะต้องเข้าสู่ระบบใหม่ในครั้งต่อไป")
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(authViewModel)
        }
        .sheet(isPresented: $showQRSheet) {
            if let profile = authViewModel.currentStudent {
                qrSheet(profile: profile)
            }
        }
    }

    // MARK: - Header

    private func header(profile: StudentProfile) -> some View {
        HStack {
            PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
                if let selectedImageData, let uiImage = UIImage(data: selectedImageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 50, height: 50)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(SWUTheme.Colors.border, lineWidth: 1))
                } else {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .frame(width: 50, height: 50)
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
            }
            .onChange(of: selectedItem) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        selectedImageData = data
                    }
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(profile.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(SWUTheme.Colors.foreground)
                Text(profile.studentId)
                    .font(.caption)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
            }
            .padding(.leading, 8)

            Spacer()

            Button(action: { showSettings = true }) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(SWUTheme.Colors.foreground)
                    .padding(12)
                    .background(SWUTheme.Colors.muted)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Quick Actions

    private func quickActions(profile: StudentProfile) -> some View {
        HStack(spacing: 12) {
            actionButton(icon: "qrcode", title: "QR", color: SWUTheme.Colors.foreground) {
                showQRSheet = true
            }
            actionButton(icon: nfcSuccess ? "checkmark.seal.fill" : "wave.3.right.circle.fill", title: nfcSuccess ? "Verified" : "NFC", color: nfcSuccess ? SWUTheme.Colors.success : SWUTheme.Colors.primary) {
                simulateNFC(studentId: profile.studentId)
            }
            actionButton(icon: "doc.on.clipboard", title: "Copy ID", color: SWUTheme.Colors.info) {
                UIPasteboard.general.string = profile.studentId
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
                ToastCenter.shared.success("คัดลอกรหัสนิสิตแล้ว", subtitle: profile.studentId)
            }
        }
    }

    private func actionButton(icon: String, title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(color)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(SWUTheme.Colors.foreground)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(SWUTheme.Colors.card)
            .cornerRadius(SWUTheme.Layout.radius)
            .overlay(
                RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                    .stroke(SWUTheme.Colors.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Info Section

    private func infoSection(profile: StudentProfile) -> some View {
        VStack(spacing: 14) {
            infoRow(icon: "building.columns.fill", title: "Faculty", value: profile.faculty)
            Divider().background(SWUTheme.Colors.border)
            infoRow(icon: "book.fill", title: "Major", value: profile.major)
            Divider().background(SWUTheme.Colors.border)
            infoRow(icon: "calendar", title: "Academic Year", value: "Year \(profile.year)")
            Divider().background(SWUTheme.Colors.border)
            infoRow(icon: "graduationcap.fill", title: "GPA", value: String(format: "%.2f", profile.gpa))
            Divider().background(SWUTheme.Colors.border)
            infoRow(icon: "star.fill", title: "Credits", value: "\(profile.creditsEarned) / \(profile.creditsRequired)")
        }
        .padding(16)
        .background(SWUTheme.Colors.card)
        .cornerRadius(SWUTheme.Layout.radius)
        .overlay(
            RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                .stroke(SWUTheme.Colors.border, lineWidth: 1)
        )
    }

    private func infoRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundColor(SWUTheme.Colors.primary)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                Text(value)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(SWUTheme.Colors.foreground)
            }
            Spacer()
        }
    }

    // MARK: - Bookings

    private var bookingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "My Bookings", count: viewModel.myBookings.count, systemImage: "calendar.badge.clock")

            if viewModel.isLoadingBookings && viewModel.myBookings.isEmpty {
                ProgressView().frame(maxWidth: .infinity, minHeight: 80)
            } else if viewModel.myBookings.isEmpty {
                emptyRow(message: "ยังไม่มีการจองห้อง")
            } else {
                VStack(spacing: 10) {
                    ForEach(viewModel.myBookings) { booking in
                        BookingRowView(booking: booking) {
                            Task { await viewModel.cancelBooking(booking) }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Applications

    private var applicationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "My Applications", count: viewModel.myApplications.count, systemImage: "doc.text.fill")

            if viewModel.isLoadingApplications && viewModel.myApplications.isEmpty {
                ProgressView().frame(maxWidth: .infinity, minHeight: 80)
            } else if viewModel.myApplications.isEmpty {
                emptyRow(message: "ยังไม่ได้สมัครโอกาสใด")
            } else {
                VStack(spacing: 10) {
                    ForEach(viewModel.myApplications) { application in
                        ApplicationRowView(application: application)
                    }
                }
            }
        }
    }

    // MARK: - Attendance
    
    private var attendanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "Attendance History", count: viewModel.myAttendance.count, systemImage: "checkmark.seal.fill")
            
            if viewModel.isLoadingAttendance && viewModel.myAttendance.isEmpty {
                ProgressView().frame(maxWidth: .infinity, minHeight: 80)
            } else if viewModel.myAttendance.isEmpty {
                emptyRow(message: "ยังไม่มีประวัติการเช็คชื่อ")
            } else {
                VStack(spacing: 10) {
                    ForEach(viewModel.myAttendance) { record in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("เช็คชื่อสำเร็จ") // We'd ideally have the course name here
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(SWUTheme.Colors.foreground)
                                
                                Text(record.timestamp.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                            }
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(SWUTheme.Colors.success)
                        }
                        .padding(14)
                        .background(SWUTheme.Colors.card)
                        .cornerRadius(SWUTheme.Layout.radius)
                        .overlay(
                            RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                                .stroke(SWUTheme.Colors.border, lineWidth: 1)
                        )
                    }
                }
            }
        }
    }

    // MARK: - Favorites

    private var favoritesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "Favorites", count: viewModel.favoriteOpportunities.count, systemImage: "heart.fill")

            if viewModel.isLoadingFavorites && viewModel.favoriteOpportunities.isEmpty {
                ProgressView().frame(maxWidth: .infinity, minHeight: 80)
            } else if viewModel.favoriteOpportunities.isEmpty {
                emptyRow(message: "ยังไม่มีรายการบันทึกไว้")
            } else {
                VStack(spacing: 10) {
                    ForEach(viewModel.favoriteOpportunities) { op in
                        HStack(spacing: 12) {
                            Image(systemName: "heart.fill")
                                .foregroundColor(SWUTheme.Colors.primary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(op.title).font(.system(size: 14, weight: .semibold))
                                Text(op.subtitle).font(.caption).foregroundColor(SWUTheme.Colors.mutedForeground)
                            }
                            Spacer()
                        }
                        .padding(14)
                        .background(SWUTheme.Colors.card)
                        .cornerRadius(SWUTheme.Layout.radius)
                        .overlay(
                            RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                                .stroke(SWUTheme.Colors.border, lineWidth: 1)
                        )
                    }
                }
            }
        }
    }

    private func sectionHeader(title: String, count: Int, systemImage: String) -> some View {
        HStack {
            Image(systemName: systemImage).foregroundColor(SWUTheme.Colors.primary)
            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(SWUTheme.Colors.foreground)
            if count > 0 {
                Text("\(count)")
                    .font(.caption.bold())
                    .foregroundColor(SWUTheme.Colors.primaryForeground)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(SWUTheme.Colors.primary)
                    .cornerRadius(10)
            }
            Spacer()
        }
    }

    private func emptyRow(message: String) -> some View {
        Text(message)
            .font(.subheadline)
            .foregroundColor(SWUTheme.Colors.mutedForeground)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(SWUTheme.Colors.muted.opacity(0.5))
            .cornerRadius(SWUTheme.Layout.radius)
    }

    // MARK: - Logout

    private var logoutButton: some View {
        Button(action: { showLogoutAlert = true }) {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("ออกจากระบบ")
            }
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(SWUTheme.Colors.destructive)
            .frame(maxWidth: .infinity)
            .padding()
            .background(SWUTheme.Colors.destructive.opacity(0.1))
            .cornerRadius(SWUTheme.Layout.radius)
        }
        .padding(.top, 8)
    }

    // MARK: - QR Sheet

    private func qrSheet(profile: StudentProfile) -> some View {
        VStack(spacing: 20) {
            Text("Student QR Code")
                .font(.title2.bold())
                .foregroundColor(SWUTheme.Colors.foreground)
                .padding(.top, 24)

            StudentQRCodeView(payload: "SWU:\(profile.studentId):\(profile.name)", size: 240)

            VStack(spacing: 4) {
                Text(profile.name)
                    .font(.headline)
                Text(profile.studentId)
                    .font(.system(.subheadline, design: .monospaced))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
            }

            Text("ให้เจ้าหน้าที่สแกน QR นี้เพื่อยืนยันตัวตน")
                .font(.caption)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
                .multilineTextAlignment(.center)

            Spacer()

            Button(action: { showQRSheet = false }) {
                Text("เสร็จสิ้น")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(SWUTheme.Colors.primaryForeground)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(SWUTheme.Colors.primary)
                    .cornerRadius(SWUTheme.Layout.radius)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - NFC Simulation

    private func simulateNFC(studentId: String) {
        withAnimation {
            showingNFCSimulation = true
            nfcSuccess = false
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation {
                showingNFCSimulation = false
                nfcSuccess = true
            }
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            
            // เพิ่ม Toast เพื่อแสดงให้ผู้ใช้เห็นว่ามีการส่งรหัสตัวเลขออกไปจริงๆ
            ToastCenter.shared.success("ส่งข้อมูล NFC สำเร็จ", subtitle: "รหัสนิสิต: \(studentId)")

            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                withAnimation {
                    nfcSuccess = false
                }
            }
        }
    }
}

#Preview {
    IdentityView()
        .environmentObject(AuthViewModel())
}
