# Nhà kính trung tâm · Vertical slice

Mở [vertical_slice_greenhouse.tscn](../scenes/vertical_slice_greenhouse.tscn) trong Godot 4.8 và nhấn **F6**. **F5** vẫn chạy game chính. Đây là một phòng thử ánh sáng độc lập, không có chuyển màn. Dùng A/D hoặc ←/→, Space để nhảy và R để về cột trái. Đứng trong vùng cột để nấp. Đèn bắt liên tục trong 0,5 giây sẽ đưa nhân vật về chỗ xuất phát.

| Bản cũ | Cảnh F6 | Mục tiêu không khí |
| --- | --- | --- |
| ![Cũ](screenshots/greenhouse.png) | ![Cảnh F6](screenshots/greenhouse_v2.png) | ![Tham chiếu 01](moodboard/01.png) |

## Chỉnh trong Inspector

- **Camera3D** · Bật Preview để so bố cục. FOV 32°, vị trí (0, 3.25, 20). Chỉnh độ mờ tiền cảnh trong Camera Attributes của WorldEnvironment.
- **Atrium** · Rotunda là mái vòm cong. Các nhóm Gallery và Orchard là từng lớp hậu cảnh. NearFrame giữ hai khung mờ sát ống kính.
- **Walkway** · Di chuyển cả WestPier hoặc EastPier để vùng Shelter đi cùng cột. Khi đổi độ rộng thân cột, chỉnh Shelter/Width theo. Hai Shape dùng chung tài nguyên rộng 1,36 m. Chọn Make Unique nếu muốn đổi một bên. Giữ cột thẳng đứng trên mặt phẳng chơi. FlowerBed chứa Poppy.
- **WorldEnvironment** · Depth Fog bắt đầu ở 21,45 m và kết thúc ở 54 m tính từ camera. Skylight chiếu từ mái, Bounce nâng sáng phía nhân vật. SunCurtain là lớp sáng giả phía sau lối đi.
- **Scanner** · Cycle 7,4 giây, Radius 5,9 m, Phase Offset tính bằng radian. Chỉnh SpotLight3D để đổi góc nón 12°, tầm 13 m và năng lượng 12,5. Khi chạy, hình nón tự khớp với đèn. Không cần chỉnh scale của Cone. Nếu thay độ cao sàn, cập nhật Floor Height. Vùng phát hiện lấy mẫu tại thân nhân vật, cao 0,95 m.
- **Player** · Mở [player.tscn](../scenes/player.tscn) để chỉnh Visual/Model và Soundscape. Mô hình tạm dùng khớp rời. Khi thay bằng rig Mixamo, thay bộ điều khiển ở Visual, giữ tín hiệu footstep, sheltered, grip_side và gốc nhân vật ở bàn chân.

## Âm thanh

Thả tệp CC0 vào `assets/audio/`, chờ Godot import rồi chạy lại F6. Khi cùng tên, OGG được ưu tiên hơn WAV. Dùng `wind` cho vùng trú, `machine` cho vùng quét, `step` cho bước chân và `breath` cho lúc bị phát hiện. Nên chuẩn bị hai bản nền có điểm nối vòng lặp êm. Soundscape/Fade Seconds mặc định 0,85 giây. Tệp nguyên bản trong repo là âm thanh tổng hợp. Các tên dùng chung cũng ảnh hưởng đến game chính.

## Kiểm tra

Chạy từ thư mục dự án sau khi import. Bài greenhouse kiểm tra hai mép mỗi cột, cả chu kỳ quét, thay đổi độ cao và góc đèn, tầm chiếu, che khuất, cảnh báo và hồi sinh.

```powershell
godot --headless --fixed-fps 60 -s tests/greenhouse.gd
godot --headless --fixed-fps 60 -s tests/motion.gd
godot --headless --fixed-fps 60 -s tests/hazards.gd
godot --headless --fixed-fps 60 -s tests/traverse.gd
```

Đo trên RTX 3050 Laptop, Godot 4.8 Forward+, MSAA 2×, Vulkan, 1920×1080, tắt V-Sync. Sau 2 giây khởi động, ghi 1.859 khung hình trong khoảng 12 giây ở vị trí ban đầu khi đèn quét. Trung bình 154,8 FPS, P95 7,57 ms, P99 8,06 ms. Chưa đo trên iGPU.
