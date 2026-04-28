import SwiftUI
import CoreImage.CIFilterBuiltins

public struct StudentQRCodeView: View {
    public let payload: String
    public let size: CGFloat

    private let context = CIContext()
    private let filter = CIFilter.qrCodeGenerator()

    public init(payload: String, size: CGFloat = 160) {
        self.payload = payload
        self.size = size
    }

    public var body: some View {
        Image(uiImage: generateQRImage())
            .interpolation(.none)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .padding(12)
            .background(Color.white)
            .cornerRadius(SWUTheme.Layout.radius)
            .overlay(
                RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                    .stroke(SWUTheme.Colors.border, lineWidth: 1)
            )
    }

    private func generateQRImage() -> UIImage {
        filter.message = Data(payload.utf8)
        filter.correctionLevel = "M"
        guard let output = filter.outputImage else {
            return UIImage(systemName: "xmark.circle") ?? UIImage()
        }
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        let scaled = output.transformed(by: transform)
        guard let cg = context.createCGImage(scaled, from: scaled.extent) else {
            return UIImage(systemName: "xmark.circle") ?? UIImage()
        }
        return UIImage(cgImage: cg)
    }
}
