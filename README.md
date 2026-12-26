# Game 2.5D

Game giải đố đi cảnh không lời, kể chuyện qua môi trường. Mục tiêu 25–35 phút với 3 hồi và 5 phân cảnh liền mạch.

## Mở dự án

Trong Godot 4, chọn **Import** và mở `project.godot`. Kiểm tra góc trên bên phải hiển thị **Forward+** và dòng khởi động trong Output ghi **RTX 3050 Laptop GPU**. **F5** chạy bản prototype Vườn trắng. Mở `scenes/movement_test.tscn` và nhấn **F6** để thử riêng chuyển động.

- A/D hoặc ←/→ để di chuyển. Space để nhảy. Giữ hướng vào gờ lúc rơi để bám, W/↑ hoặc Space để leo, S/↓ để thả.
- Đứng cạnh chậu, giữ E và di chuyển để đẩy hoặc kéo. Đứng sau cột để nấp. R đưa về checkpoint. Esc mở menu.
- [Nhật ký kiểm thử và lỗi](docs/PLAYTEST.md) · [GDD](docs/GDD.md)

Chạy kiểm tra từ thư mục gốc bằng Godot 4.8 sau khi import.

```powershell
godot --headless --import
godot --headless --fixed-fps 60 -s tests/motion.gd
godot --headless --fixed-fps 60 -s tests/traverse.gd
```

Preset Windows dùng tệp `build/templates/windows_release_x86_64.exe` của Godot 4.8 stable. Tạo thư mục `build/Windows` và đặt tệp trống `build/.gdignore` trước khi xuất bằng `godot --headless --export-release "Windows Desktop"`.

## Thư mục

| Đường dẫn | Nội dung |
| --- | --- |
| `scenes/` | Cảnh và đối tượng tái sử dụng |
| `scripts/` | GDScript |
| `assets/models/` | Mô hình và hoạt ảnh |
| `assets/textures/` | Ảnh bề mặt |
| `assets/audio/` | Âm thanh |
| `shaders/` | Shader |
| `ui/` | Giao diện và theme |
| `docs/` | [GDD](docs/GDD.md) và tài liệu dự án |

## Quy ước đặt tên

Dùng tiếng Anh, ký tự ASCII, không có khoảng trắng. Đặt tên theo vai trò của đối tượng.

| Thành phần | Quy ước | Ví dụ |
| --- | --- | --- |
| Thư mục, tệp | snake_case | `player.tscn`, `player.gd`, `light_beam.gdshader` |
| Node, lớp GDScript | PascalCase | `Player`, `LedgeRay`, `HeavyCrate` |
| Biến, tham số | snake_case | `move_speed`, `delta` |
| Biến bool | Dùng is_, has_ hoặc can_ | `can_climb` |
| Hàm, tín hiệu | snake_case | `grab_ledge()`, `ledge_grabbed` |
| Thành viên nội bộ | Bắt đầu bằng _ | `_jump_timer`, `_update_velocity()` |
| Hằng số, giá trị enum | UPPER_SNAKE_CASE | `COYOTE_TIME` |

Đặt cảnh và script chính cùng tên gốc. Ví dụ node `Player` trong `scenes/player.tscn` dùng `scripts/player.gd`. Giữ nguyên tên callback của Godot như `_physics_process(delta)`.

## Sau mỗi mốc

Mở và kiểm tra trong Godot. Xem `git status` trước khi commit. Giữ các tệp `.uid` và `.import` đi cùng tài nguyên. Tệp `.gitkeep` giúp Git lưu thư mục trống.
