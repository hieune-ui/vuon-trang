# Vườn trắng · The White Orchard

Một đứa trẻ tóc đen tìm đường ra khỏi nhà kính nơi mọi hàng cây đều trắng muốt. Trong game giải đố đi cảnh 2.5D không lời này, người chơi leo gờ, dịch chuyển chậu cây và nấp khỏi ánh đèn quét.

![Nhân vật đứng sau cột và quan sát đèn quét bên bông hoa đỏ](docs/screenshots/greenhouse.png)

**Bản thử nghiệm** · Godot 4.8 stable · GDScript · Forward+ · Windows x64

Ba hồi gồm năm cảnh liền mạch, từ Vườn ươm qua Khu phân loại, Nhà kính trung tâm, Phòng thanh lọc đến Khu vườn hoang. Lượt tự động biết sẵn đường đi mất khoảng 28 phút mô phỏng. Thời lượng chơi lần đầu chưa được đo với người chơi thật.

[Thiết kế game](docs/GDD.md) · [Kiểm thử và lỗi còn lại](docs/PLAYTEST.md) · [Moodboard](docs/moodboard)

## Chạy từ mã nguồn

1. Cài Godot 4.8 bản tiêu chuẩn và Git. Dùng tài khoản có quyền truy cập repo riêng tư.
2. Chạy hai lệnh sau để lấy mã nguồn.

```powershell
git clone https://github.com/hieune-ui/vuon-trang.git
cd vuon-trang
```

3. Trong Godot Project Manager, chọn **Import**, mở `project.godot` và chờ nhập tài nguyên. Tên dự án trong Godot là **Game 2.5D**.
4. Nhấn **F5** rồi chọn **Chơi** để bắt đầu. Để thử riêng chuyển động, mở `scenes/movement_test.tscn` và nhấn **F6**.

Nếu đã có bản ZIP Windows, giải nén toàn bộ rồi chạy `WhiteOrchard.exe`. Giữ `WhiteOrchard.pck` cùng thư mục với EXE. Git không theo dõi thư mục `build/`.

## Điều khiển

| Phím | Thao tác |
| --- | --- |
| A / D hoặc ← / → | Di chuyển, giữ hướng vào gờ khi rơi để tự bám |
| Space | Nhảy, hoặc leo khi đang bám |
| W / ↑ và S / ↓ | Leo lên và thả tay khi bám gờ |
| Giữ E + hướng di chuyển | Đẩy hoặc kéo chậu khi đứng sát |
| R | Trở về checkpoint và đặt lại câu đố |
| Esc | Tạm dừng hoặc tiếp tục |

Đứng sau cột để nấp. Quan sát hướng đèn trước khi băng qua vùng sáng.

## Hai nhánh Git

- **main** là nhánh mặc định, lưu các mốc đã kiểm thử.
- **dev** dùng để phát triển và sửa lỗi. Sau khi clone, chạy `git switch dev` trước khi chỉnh sửa. Đẩy thay đổi bằng `git push origin dev` rồi mở pull request từ `dev` vào `main` khi đã kiểm thử.

## Kiểm thử tự động

Chạy từ thư mục gốc. Nếu lệnh `godot` chưa có trong PATH, thay bằng đường dẫn tới Godot 4.8 bản console.

```powershell
godot --headless --import
godot --headless --fixed-fps 60 -s tests/motion.gd
godot --headless --fixed-fps 60 -s tests/hazards.gd
godot --headless --fixed-fps 60 -s tests/traverse.gd
godot --headless --fixed-fps 60 -s tests/traverse.gd -- --retry
```

Hai bài đầu kiểm tra nhảy, bám gờ, ẩn nấp và hồi sinh. Hai lượt cuối chạy toàn tuyến, trong đó `--retry` thử đặt lại năm lần. Kiểm tra dòng `END` và mã thoát 0.

## Xuất bản Windows x64

Tạo thư mục bên dưới, rồi lấy `windows_release_x86_64.exe` từ gói export templates Godot 4.8 stable và đặt vào `build/templates/`.

```powershell
New-Item -ItemType Directory -Force build/templates, build/Windows
New-Item -ItemType File -Force build/.gdignore
```

Khi tệp mẫu đã có, chạy `godot --headless --export-release "Windows Desktop"`. Đóng gói cả EXE và PCK trong `build/Windows/`.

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
| `tests/` | Kiểm thử chuyển động, đèn quét và toàn tuyến |
| `tools/` | Tạo mô hình Blender, âm thanh và xem thử mô-đun |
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
