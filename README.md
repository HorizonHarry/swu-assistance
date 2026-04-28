# SWU Dashboard Assistance 🎓

แอปพลิเคชันผู้ช่วยอัจฉริยะสำหรับนิสิตมหาวิทยาลัยศรีนครินทรวิโรฒ (SWU) ที่รวบรวมข้อมูลการเรียน กิจกรรม และการเข้าถึงสิ่งอำนวยความสะดวกในมหาวิทยาลัยไว้ในที่เดียว

An intelligent dashboard application for Srinakharinwirot University (SWU) students, centralizing academic information, campus activities, and facility access.

---

## 🚀 ฟีเจอร์หลัก (Key Features)

- **Personalized Dashboard**: หน้าจอ Bento-style ที่แสดงข้อมูลเกรดเฉลี่ย (GPA), ตารางเรียนรายวัน, และสถิติการเข้าใช้ห้องสมุด
- **Campus Spaces**: ระบบค้นหาและจองห้องอ่านหนังสือ ฟิตเนส และสิ่งอำนวยความสะดวกต่างๆ พร้อมกราฟแสดงความหนาแน่นแบบ Real-time
- **Opportunities Feed**: แหล่งรวมโปรแกรมแลกเปลี่ยน ทุนการศึกษา และการฝึกงาน พร้อมระบบติดตามสถานะการสมัคร
- **Digital Student ID**: บัตรนิสิตดิจิทัลที่รองรับ QR Code และ NFC สำหรับการเช็คอินและยืนยันตัวตน
- **Smart Notifications**: ระบบแจ้งเตือนกิจกรรมและตารางเรียนล่วงหน้า 30 นาที

## 🛠 เทคโนโลยีที่ใช้ (Tech Stack)

- **Language**: Swift 6 (Modern Concurrency - async/await)
- **Framework**: SwiftUI
- **Architecture**: MVVM (Model-View-ViewModel)
- **Security**: Keychain Services สำหรับเก็บ Token และ LocalAuthentication (Face ID/Touch ID)
- **Data Layer**: Protocol-oriented design พร้อม Mock Data Store ที่จำลองการทำงานของ API จริง

---

## 📈 สถานะโครงการ (Project Status)

ปัจจุบันโครงการอยู่ใน **Phase 5** โดยพัฒนาฟีเจอร์หลักเสร็จสมบูรณ์แล้ว (Core Features Completed)

- [x] Phase 1: Foundation & Auth System
- [x] Phase 2: Bento Dashboard Upgrade
- [x] Phase 3: Identity & Student Card
- [x] Phase 4: Spaces & Opportunities Modules
- [ ] Phase 5: Design System Polish & Testing (Current)

ดูรายละเอียดความคืบหน้าเพิ่มเติมได้ที่ [PROGRESS.md](./PROGRESS.md)

---

## 🛠 วิธีการติดตั้ง (Installation)

1. Clone repository:
   ```bash
   git clone <repository-url>
   ```
2. เปิดไฟล์ `SwuDashboardAssistance.xcodeproj` ด้วย Xcode 15.0+
3. เลือก Simulator หรืออุปกรณ์ที่ต้องการและกด **Run (Cmd + R)**

---

## 📄 ใบอนุญาต (License)
โปรเจกต์นี้จัดทำขึ้นเพื่อการศึกษา (Educational Purpose Only)
