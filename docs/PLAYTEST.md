# Vườn trắng · Nhật ký thử nghiệm và các việc còn lại

**Bản prototype Windows x64 · Godot 4.8 Forward+**. GDD là mục tiêu thiết kế. Chưa đạt điều kiện gắn tag v0.1-greybox hoặc phát hành chính thức.

| Mốc | Có thể kiểm tra | Còn thiếu |
| --- | --- | --- |
| 3–4 | F6 tại scenes/movement_test.tscn. F5 mở menu, điều khiển và kéo chậu. R đặt lại checkpoint. | Chỉnh cảm giác theo người chơi. Kiểm tra hai phía của từng gờ và thử thả bằng S. |
| 5–6 | Năm vùng trên cùng một tuyến dài khoảng 180 đơn vị. Bài thử chạy liên tục qua hai chậu làm bậc, kéo chậu về vạch đồng, che cảm biến xanh và thoát đèn. | **P0** Tuyến nhanh chỉ khoảng 47 giây. Cần mở rộng bố cục thực sự trong 5 cảnh, thêm khoảng quan sát và biến thể câu đố rồi đo lại 25–35 phút. Không kéo dài bằng cách giảm tốc độ. |
| 7–11 | Cây, khung vòm Blender, chuyển động khớp đơn giản, sương theo chiều sâu, shader nón sáng, âm thanh tổng hợp. | **P1** Chưa có rig Mixamo, AnimationTree, bộ mô-đun đầy đủ hay màn mẫu 3–5 phút đạt chuẩn nghệ thuật. Cần kiểm tra độ rõ gờ, hòa âm và đồng bộ bước chân. |
| 12–16 | Dựng cảnh tự động lúc chạy, chuyển màu và âm nền theo vị trí, truy đuổi, kéo xa máy quay khi kết thúc. | **P1** tools/preview_kit.gd đã qua kiểm tra cú pháp, dùng cho cảnh Node3D trống. Chưa thử trực tiếp trong editor. Cảnh rượt ngắn, đèn thường chỉ bắt sau thời gian phơi sáng, có thể chạy qua nếu đúng nhịp. Cần tinh chỉnh khoảng báo trước, hình người sau kính, ánh nắng và bố cục mái vòm theo ảnh 01/04/08. |
| 17–19 | Hạt bụi, rung máy, menu, âm lượng và kích thước cửa sổ. Có preset xuất Windows. | **P1** Chưa có 5–8 người blind test, 2–3 máy hay số đo ổn định 60 FPS trên cấu hình thấp. Chưa lưu tùy chọn giữa các phiên. |
| 20 | Bộ media cục bộ trong build/media và bản Windows trong build/Windows. | Chưa đăng itch.io. Trang quản lý yêu cầu đăng nhập và xác minh. Không gọi bản này là game hoàn chỉnh. |

## Kết quả đo trên máy phát triển

Godot 4.8 Forward+, RTX 3050 Laptop, V-Sync bật, cửa sổ mặc định. 49 lần báo FPS theo giây ở 165 FPS khi chạy tests/traverse.gd. Đây không phải số đo 1% low. Compatibility mới thử mở menu trên cùng GPU. Bài chạy nhanh tới x > 179 ở tick 2827, bài có dừng quan sát hồi sinh tại x = 63 và 99. Quay lại bằng Godot Editor với lệnh sau.

```powershell
godot --write-movie build/run.avi --fixed-fps 60 -s tests/traverse.gd -- --capture
```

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
