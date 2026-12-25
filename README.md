# BeruXBoss External – iOS Prototype + App Integrity

Prototype SwiftUI độc lập mô phỏng giao diện ESP bằng dữ liệu giả lập.

## Thành phần
- ESP boxes, labels, khoảng cách, Target/Ally và danh sách mock entities.
- Các công tắc điều khiển lớp hiển thị.
- Kiểm tra integrity của `security-policy.json` bằng SHA-256 (CryptoKit).
- Kiểm tra Bundle Identifier và các cờ chính sách mô phỏng.
- Có thể chạy lại kiểm tra integrity trong giao diện.

## Giới hạn bảo mật
Đây là lớp **phát hiện sửa đổi tài nguyên được đóng gói**, không phải giải pháp anti-ban.
Nó không chứng minh toàn bộ executable chưa bị patch, không thay thế code signing/notarization,
App Attest hoặc xác minh phía máy chủ. Hash kỳ vọng nằm trong mã ứng dụng; một đối thủ có khả năng
patch executable có thể sửa cả phép kiểm tra. Dùng Apple code signing và quy trình phát hành
đáng tin cậy cho kiểm soát toàn vẹn thực tế.

Không có kết nối game, đọc bộ nhớ tiến trình, inject/hook, bypass anti-cheat hoặc né phát hiện.

## Build bằng Xcode
1. Cài Xcode và XcodeGen.
2. Mở Terminal tại thư mục dự án.
3. Chạy:
   ```bash
   xcodegen generate
   open BeruXBossExternal.xcodeproj
   ```
4. Chọn iPhone Simulator hoặc thiết bị đã cấu hình signing, sau đó Build & Run.

## Cấu trúc
- `BeruXBossExternalApp.swift`: entry point.
- `ContentView.swift`: giao diện, renderer và trạng thái integrity.
- `MockModels.swift`: dữ liệu thực thể giả lập.
- `SecurityIntegrity.swift`: kiểm tra SHA-256 và bundle ID.
- `security-policy.json`: tài nguyên được kiểm tra.
- `project.yml`: cấu hình XcodeGen.

## GitHub Actions
- Runner: `macos-15`, nhãn GitHub-hosted hợp lệ.
- Dùng Xcode có sẵn trên runner, không hard-code đường dẫn Xcode 15.2.
- Tự cài XcodeGen nếu thiếu.
- Build archive và đóng gói IPA **unsigned**.
- Upload IPA, SHA-256 và log build thành artifact.

Lưu ý: IPA unsigned không cài trực tiếp được lên iPhone. Cần ký bằng quy trình Apple hợp lệ trước khi cài.
