import SwiftUI

struct StudentCardView: View {
    let profile: StudentProfile
    @State private var isFlipped = false
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            if rotation <= 90 || rotation > 270 {
                cardFront
            } else {
                cardBack
                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
            }
        }
        .frame(width: 340, height: 210)
        .rotation3DEffect(.degrees(rotation), axis: (x: 0, y: 1, z: 0))
        .onTapGesture {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                rotation += 180
                if rotation >= 360 { rotation = 0 }
            }
        }
    }
    
    var cardFront: some View {
        ZStack(alignment: .topLeading) {
            // Background with SWU Red Gradient
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [SWUTheme.Colors.primary, Color(red: 0.6, green: 0, blue: 0)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    // Decorative patterns
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 40)
                        .offset(x: 150, y: -100)
                )
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
            
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("SRINAKHARINWIROT")
                            .font(.system(size: 14, weight: .black))
                        Text("UNIVERSITY")
                            .font(.system(size: 14, weight: .black))
                    }
                    .foregroundColor(.white)
                    
                    Spacer()
                    
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(20)
                
                Spacer()
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(profile.name.uppercased())
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(profile.studentId)
                        .font(.system(.body, design: .monospaced))
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(.horizontal, 20)
                
                Spacer()
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("FACULTY")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(.white.opacity(0.6))
                        Text(profile.faculty.uppercased())
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Text("STUDENT")
                        .font(.system(size: 12, weight: .black))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.white)
                        .foregroundColor(SWUTheme.Colors.primary)
                        .cornerRadius(4)
                }
                .padding(20)
            }
        }
    }
    
    var cardBack: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(white: 0.15))
                .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
            
            VStack(spacing: 15) {
                Rectangle()
                    .fill(Color.black)
                    .frame(height: 40)
                    .padding(.top, 20)
                
                Spacer()
                
                // Actual QR Code Area
                VStack(spacing: 8) {
                    StudentQRCodeView(payload: "SWU:\(profile.studentId):\(profile.name)", size: 80)
                    
                    Text("SCAN FOR ACCESS")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                Text("In case of loss, please return to SWU Registrar Office.")
                    .font(.system(size: 8))
                    .foregroundColor(.white.opacity(0.4))
                    .padding(.bottom, 15)
            }
        }
    }
}
