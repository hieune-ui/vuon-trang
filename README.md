# Game 2.5D

Game giải đố đi cảnh không lời, kể chuyện qua môi trường. Mục tiêu 25–35 phút với 3 hồi và 5 phân cảnh liền mạch.

## Mở dự án

Trong Godot 4, chọn **Import** và mở `project.godot`. Kiểm tra góc trên bên phải hiển thị **Forward+** và dòng khởi động trong Output ghi **RTX 3050 Laptop GPU**. Tuần 1 chưa có cảnh chính để chạy bằng F5.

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
