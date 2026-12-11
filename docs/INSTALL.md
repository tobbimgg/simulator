# Cài đặt Zombie Survival trong Roblox Studio

> Repository chứa source code. Để chạy game, cần import các Script/ModuleScript vào một Roblox place trong Roblox Studio trên Windows hoặc macOS. Android có thể dùng để xem/chỉnh sửa tệp GitHub, nhưng không chạy Roblox Studio chính thức.

## 1. Tạo cấu trúc trong Explorer

- **ReplicatedStorage**
  - Folder: `Modules`
    - ModuleScript: `GameConfig` — dán `src/ReplicatedStorage/Modules/GameConfig.lua`
    - ModuleScript: `WeaponConfig` — dán `src/ReplicatedStorage/Modules/WeaponConfig.lua`
- **ServerScriptService**
  - Script: `ZombieSurvival` — dán `src/ServerScriptService/ZombieSurvival.server.lua`
- **StarterPlayer > StarterPlayerScripts**
  - LocalScript: `ZombieClient` — dán `src/StarterPlayer/StarterPlayerScripts/ZombieClient.client.lua`

Server tự tạo RemoteEvents, HUD và bản đồ khi chạy.

## 2. Chạy thử
1. Mở Roblox Studio, tạo một Baseplate.
2. Tạo đúng cấu trúc ở trên và dán source vào từng đối tượng.
3. Chọn Test → Start với 1–2 clients.
4. Kiểm tra Output để xem lỗi trước khi publish.

## 3. Điều khiển
- Di chuyển: joystick mặc định của Roblox.
- Bắn: nút BẮN trên màn hình; trên PC dùng chuột trái.
- Nạp đạn: nút NẠP; trên PC dùng phím R.
- Camera: góc nhìn thứ ba mặc định, có thể zoom.

## 4. Giới hạn prototype
- Zombie hiện là NPC hình khối đơn giản, chưa có animation.
- AI dùng Humanoid:MoveTo; chướng ngại vật phức tạp có thể khiến zombie bị kẹt.
- Wave, ammo và damage do server xử lý; chưa có lưu dữ liệu, lobby hoặc matchmaking.
- Đặt Max Players = 6 trong Game Settings.
- Chưa được Studio kiểm thử trong phiên này. Hãy kiểm tra trước khi phát hành.
