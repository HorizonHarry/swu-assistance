import Foundation

public enum SWUAPIError: LocalizedError, Equatable {
    case networkUnavailable
    case unauthorized
    case notFound
    case serverError(Int)
    case decodingFailed
    case timeout
    case unknown(String)
    
    public var errorDescription: String? {
        switch self {
        case .networkUnavailable:
            return "ไม่สามารถเชื่อมต่ออินเทอร์เน็ตได้ กรุณาตรวจสอบการเชื่อมต่อของคุณ"
        case .unauthorized:
            return "เซสชันหมดอายุหรือไม่ได้รับอนุญาต กรุณาเข้าสู่ระบบใหม่"
        case .notFound:
            return "ไม่พบข้อมูลที่คุณค้นหา"
        case .serverError(let code):
            return "เกิดข้อผิดพลาดจากเซิร์ฟเวอร์ (รหัส: \(code)) กรุณาลองใหม่อีกครั้งในภายหลัง"
        case .decodingFailed:
            return "เกิดข้อผิดพลาดในการประมวลผลข้อมูล"
        case .timeout:
            return "การเชื่อมต่อใช้เวลานานเกินไป กรุณาลองใหม่อีกครั้ง"
        case .unknown(let message):
            return "เกิดข้อผิดพลาดที่ไม่รู้จัก: \(message)"
        }
    }
}
