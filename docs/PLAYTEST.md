# Vườn trắng · Nhật ký thử nghiệm và các việc còn lại

**Bản prototype Windows x64 · Godot 4.8 Forward+**. GDD là mục tiêu thiết kế. Chưa đạt điều kiện gắn tag v0.1-greybox hoặc phát hành chính thức.

| Mốc | Có thể kiểm tra | Còn thiếu |
| --- | --- | --- |
| 3–4 | F6 tại scenes/movement_test.tscn. F5 mở menu, điều khiển và kéo chậu. R đặt lại checkpoint. | Chỉnh cảm giác theo người chơi. Kiểm tra hai phía của từng gờ và thử thả bằng S. |
| 5–6 | Năm cảnh, 66 đoạn nối liền, 100 đơn vị mỗi đoạn. Tải đoạn hiện tại và hai đoạn kế bên. | Đo thời lượng lần đầu với người chơi thật và đánh dấu các bố cục lặp. |
| 7–11 | Cây, khung vòm Blender, chuyển động khớp đơn giản, sương theo chiều sâu, shader nón sáng, âm thanh tổng hợp. | **P1** Chưa có rig Mixamo, AnimationTree, bộ mô-đun đầy đủ hay màn mẫu 3–5 phút đạt chuẩn nghệ thuật. Cần kiểm tra độ rõ gờ, hòa âm và đồng bộ bước chân. |
| 12–16 | Dựng cảnh tự động lúc chạy, chuyển màu và âm nền theo vị trí, truy đuổi, kéo xa máy quay khi kết thúc. | **P1** tools/preview_kit.gd đã qua kiểm tra cú pháp, dùng cho cảnh Node3D trống. Chưa thử trực tiếp trong editor. Đoạn truy đuổi dài 600 đơn vị. Đèn thường chỉ bắt sau thời gian phơi sáng, có thể chạy qua nếu đúng nhịp. Cần tinh chỉnh khoảng báo trước, hình người sau kính, ánh nắng và bố cục mái vòm theo ảnh 01/04/08. |
| 17–19 | Hạt bụi, rung máy, menu, âm lượng và kích thước cửa sổ. Có preset xuất Windows. | **P1** Chưa có 5–8 người blind test, 2–3 máy hay số đo ổn định 60 FPS trên cấu hình thấp. Chưa lưu tùy chọn giữa các phiên. |
| 20 | Bản mới ở build/Orchard-28. Bộ media trong build/media và build/Windows thuộc prototype cũ. | Chưa đăng itch.io. Trang quản lý yêu cầu đăng nhập và xác minh. Không gọi bản này là game hoàn chỉnh. |

## Kiểm tra bản Windows mở rộng

F5 mở toàn tuyến. Giải nén cả hai tệp từ `build/WhiteOrchard-28min-Windows.zip` vào cùng thư mục. Trên máy phát triển có thể mở trực tiếp `build/Orchard-28/WhiteOrchard.exe`.

| Cảnh | GDD | Chạy tự động (giây) | Thử thách |
| --- | ---: | ---: | --- |
| Vườn ươm | 4 phút | 238,03 | Khe có đáy, bậc, gờ cao, đường leo nhiều tầng |
| Khu phân loại | 6 phút | 352,63 | Kéo dưới mái, hai chậu, mở chốt rồi dùng lại chậu |
| Nhà kính trung tâm | 7 phút | 434,28 | Hai hướng quét, cột trú, chặn tia bằng chậu |
| Phòng thanh lọc | 8 phút | 480,00 | Cửa liên hoàn, đổi phía, kết hợp đèn và leo, truy đuổi |
| Khu vườn hoang | 3 phút | 174,58 | Rễ cây và bậc thấp, không bị bắt, toàn cảnh cuối |

Tổng 1.679,53 giây mô phỏng (27 phút 59,53 giây) trên PCK xuất từ Godot 4.8. Kịch bản biết vị trí đích, điều khiển bằng Input ở 60 tick/giây, không chỉnh vị trí hay bỏ va chạm, có chờ theo pha đèn. Lượt khác có năm lần nhấn R mất 1.753,02 giây. Chưa đo thời gian khám phá tự nhiên. Các đoạn tái sử dụng mẫu địa hình và câu đố theo thứ tự khác nhau.

Bản Windows đã mở bằng Forward+ trên RTX 3050 Laptop và thoát mã 0. Chưa đo lại FPS cả tuyến. Bài hazards riêng đặt nhân vật tại các điểm kiểm tra, xác nhận đứng sau cột an toàn và bị bắt sẽ về checkpoint 2400 hoặc 5200.

~~~powershell
godot --headless --fixed-fps 60 -s tests/motion.gd
godot --headless --fixed-fps 60 -s tests/hazards.gd
godot --headless --fixed-fps 60 -s tests/traverse.gd
godot --headless --fixed-fps 60 -s tests/traverse.gd -- --retry
godot --headless --main-pack build/Orchard-28/WhiteOrchard.pck --fixed-fps 60 -s "$PWD/tests/traverse.gd"
~~~

## Lỗi và tình huống cần tái hiện

- **P1** Kéo chậu vượt vạch, nhảy về phía cửa rồi trở lại. Nếu mất đường về, dùng R. Thử cả trường hợp ép chậu sát gờ và thả E khi đang di chuyển.
- **P1** Nấp sát mép cột, đứng trên chậu và quay ngược qua các vùng zoom. So vùng an toàn với bóng đổ. Va chạm đèn dùng tia tới thân và vùng ẩn, không đọc trực tiếp bóng GPU.
- **P2** Lần thử ghi phim bằng EXE phát hành với đường dẫn tương đối trả mã -1073741819. Khởi động thông thường thành công. Dùng Godot Editor Movie Maker để ghi hình.
- **P2** Các âm nền phát lại theo vòng. Nghe bằng tai nghe ở lối chuyển hồi, kiểm tra tiếng ngắt và cân bằng với hiệu ứng.

- **P2** Khi thoát chế độ quay sau 70 giây, Godot báo 3 tài nguyên âm thanh còn được giữ. Bản headless tắt âm thanh không gặp lỗi này. Kiểm tra lại khi quay bằng script và khi thoát lúc đang chơi.
- Windows Application Control chặn bản EXE nhúng PCK. Bản cuối dùng hai tệp riêng, đã chạy thành công trên RTX 3050. Không tắt bảo vệ Windows.

## Blind test

Cho từng người chơi một lượt độc lập, không chỉ đường. Xin phép trước khi ghi màn hình. Ghi theo mẫu dưới đây. Ưu tiên sửa điểm có từ hai người kẹt hoặc hiểu sai.

| Mã lượt | Máy, độ phân giải, FPS | Cảnh và mốc video | Thao tác, kỳ vọng, kết quả | Số lần chết / R | Phút hoàn thành |
| --- | --- | --- | --- | --- | --- |
| | | | | | |

## Tài nguyên

Mô hình do tools/kit.py tạo trong Blender. Hiệu ứng âm thanh gốc do tools/foley.py tổng hợp. Không sử dụng bản ghi Freesound hoặc nhạc bên ngoài. Moodboard chỉ dùng tham khảo và được loại khỏi gói trò chơi.
