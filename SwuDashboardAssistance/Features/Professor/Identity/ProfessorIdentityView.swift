import SwiftUI
import PhotosUI

public struct ProfessorIdentityView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showLogoutAlert = false
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                if let profile = authViewModel.currentProfessor {
                    header(profile: profile)

                    ProfessorCardView(profile: profile)
                        .padding(.top, 4)

                    infoSection(profile: profile)

                    logoutButton
                } else {
                    Text("ไม่พบข้อมูลโปรไฟล์")
                        .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                        .padding(.top, 100)
                }
            }
            .padding(.top, 20)
            .padding(.bottom, 110)
            .padding(.horizontal, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SWUTheme.Colors.Professor.pageBackground.edgesIgnoringSafeArea(.all))
        .alert("ออกจากระบบ?", isPresented: $showLogoutAlert) {
            Button("ยกเลิก", role: .cancel) {}
            Button("ออกจากระบบ", role: .destructive) {
                Task { await authViewModel.logout() }
            }
        } message: {
            Text("คุณจะต้องเข้าสู่ระบบใหม่ในครั้งต่อไป")
        }
    }

    private func header(profile: ProfessorProfile) -> some View {
        HStack {
            PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
                if let selectedImageData, let uiImage = UIImage(data: selectedImageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(SWUTheme.Colors.Professor.cardBorder, lineWidth: 2))
                } else {
                    Image(systemName: "person.crop.circle.badge.checkmark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .foregroundColor(SWUTheme.Colors.Professor.primaryBlue)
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
                    .font(SWUTheme.Typography.title)
                    .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
                Text("อาจารย์ประจำภาควิชา")
                    .font(SWUTheme.Typography.caption)
                    .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
            }
            .padding(.leading, 8)

            Spacer()
        }
    }

    private func infoSection(profile: ProfessorProfile) -> some View {
        VStack(spacing: 14) {
            infoRow(icon: "building.columns.fill", title: "คณะ", value: profile.faculty)
            Divider().background(SWUTheme.Colors.Professor.cardBorder)
            infoRow(icon: "briefcase.fill", title: "ภาควิชา", value: profile.department)
            Divider().background(SWUTheme.Colors.Professor.cardBorder)
            infoRow(icon: "person.text.rectangle.fill", title: "รหัสบุคลากร", value: profile.professorId)
        }
        .padding(20)
        .background(SWUTheme.Colors.Professor.cardBackground)
        .cornerRadius(SWUTheme.Layout.radius)
        .overlay(
            RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                .stroke(SWUTheme.Colors.Professor.cardBorder, lineWidth: 1)
        )
    }

    private func infoRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundColor(SWUTheme.Colors.Professor.primaryBlue)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(SWUTheme.Typography.caption)
                    .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                Text(value)
                    .font(SWUTheme.Typography.body.weight(.medium))
                    .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
            }
            Spacer()
        }
    }

    private var logoutButton: some View {
        Button(action: { showLogoutAlert = true }) {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("ออกจากระบบ")
            }
            .font(SWUTheme.Typography.headline)
            .foregroundColor(SWUTheme.Colors.destructive)
            .frame(maxWidth: .infinity)
            .padding()
            .background(SWUTheme.Colors.destructive.opacity(0.1))
            .cornerRadius(SWUTheme.Layout.radius)
        }
        .padding(.top, 12)
    }
}

struct ProfessorCardView: View {
    let profile: ProfessorProfile
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Image("swu_logo_white") // Assuming there's a logo or placeholder
                    .resizable()
                    .scaledToFit()
                    .frame(height: 30)
                
                Spacer()
                
                Text("STAFF CARD")
                    .font(.system(size: 14, weight: .black))
                    .tracking(2)
            }
            
            Spacer()
            
            VStack(alignment: .leading, spacing: 4) {
                Text(profile.name.uppercased())
                    .font(.system(size: 22, weight: .bold))
                
                Text(profile.professorId)
                    .font(.system(.subheadline, design: .monospaced))
                    .opacity(0.8)
            }
            
            HStack {
                VStack(alignment: .leading) {
                    Text("FACULTY")
                        .font(.system(size: 8, weight: .bold))
                    Text(profile.faculty)
                        .font(.system(size: 12, weight: .semibold))
                }
                
                Spacer()
                
                Image(systemName: "checkmark.seal.fill")
                    .font(.title2)
            }
        }
        .padding(24)
        .frame(height: 220)
        .background(
            LinearGradient(
                colors: [SWUTheme.Colors.Professor.darkNavy, SWUTheme.Colors.Professor.primaryBlue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .foregroundColor(.white)
        .cornerRadius(20)
        .shadow(color: SWUTheme.Colors.Professor.primaryBlue.opacity(0.3), radius: 10, x: 0, y: 5)
    }
}
