# Personal Expense App

Ứng dụng Flutter quản lý chi tiêu cá nhân (Firebase Authentication + Cloud Firestore)
theo yêu cầu **Dự án 4: Quản lý Chi tiêu Cá nhân (Mức độ Nâng cao)**.

## Tính năng chính

- Đăng ký / Đăng nhập với Firebase Authentication
- Mỗi user có collection `transactions` riêng trong `users/{uid}/transactions`
- Thêm giao dịch: số tiền, mô tả, danh mục, ngày
- Xem lịch sử giao dịch realtime với `StreamBuilder` + Firestore
- Sử dụng `CustomScrollView` + SliverAppBar + SliverList cho hiệu ứng cuộn mượt
- Vẽ biểu đồ Pie chart chi tiêu theo danh mục bằng `CustomPainter`
- Giao diện hiện đại, card bo góc, bottom navigation 3 tab

## Chuẩn bị Firebase

1. Tạo project Firebase, bật Authentication (Email/Password) + Firestore
2. Thêm app Android + iOS
3. Tải `google-services.json` (Android) và `GoogleService-Info.plist` (iOS)
4. Dùng **FlutterFire CLI** tạo file `firebase_options.dart` hoặc gọi `Firebase.initializeApp()` mặc định
5. Cập nhật lại phần `Firebase.initializeApp()` trong `main.dart` nếu dùng FlutterFire CLI.

## Chạy project

```bash
flutter pub get
flutter run
```
