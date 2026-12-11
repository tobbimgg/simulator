# Hướng dẫn cài đặt Simulator V1

## Trong Roblox Studio
1. Tạo một experience Baseplate.
2. Trong Explorer, vào `ServerScriptService` → dấu `+` → `Script`.
3. Sao chép nội dung `src/ServerScriptService/SimulatorServer.server.lua` vào Script.
4. Vào `StarterPlayer` → `StarterPlayerScripts` → dấu `+` → `LocalScript`.
5. Sao chép nội dung `src/StarterPlayer/StarterPlayerScripts/SimulatorClient.client.lua` vào LocalScript.
6. Publish experience.
7. Để thử DataStore trong Studio, bật quyền truy cập API Services trong phần Security của experience thử nghiệm đáng tin cậy.
8. Chạy thử bằng tài khoản phụ trước khi công khai.

## Android
- Dùng GitHub trong Chrome hoặc ứng dụng GitHub để quản lý mã nguồn.
- Có thể dùng Acode để chỉnh sửa Luau.
- Roblox Studio chính thức không chạy trực tiếp trên Android. Việc kiểm thử và xuất bản cần Roblox Studio trên Windows/macOS hoặc máy tính từ xa tương thích.

## Lưu ý bảo mật
- Client chỉ gửi yêu cầu click; server tự cộng Coins.
- Không nhận số Coins do client gửi lên.
- Mọi RemoteEvent mới cần được kiểm tra và giới hạn tần suất ở server.
- DataStore có thể lỗi tạm thời; cần kiểm tra log và thử lưu/tải trước khi phát hành.
