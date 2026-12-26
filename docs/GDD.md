# Vườn trắng · The White Orchard

**GDD · Tuần 2** — Giải đố đi cảnh 2.5D · 28 phút dự kiến · 5 cảnh liền mạch · Không lời thoại hay chữ hướng dẫn

**Cốt truyện ẩn** — Một đứa trẻ tóc đen tỉnh dậy giữa những hàng cây trắng giống hệt nhau dưới mái vòm. Khi thấy đèn quét tẩy trắng một bông hoa đỏ, em dần hiểu vì sao những hình người trong vườn đều trắng muốt và bất động.

## Ba hồi

| Hồi | Màu chủ đạo | Ánh sáng, âm thanh và góc máy |
| --- | --- | --- |
| I · Bình yên giả tạo | Trắng ngà `#D6D8D2` | Khung rộng, mái tóc đen nhỏ bé. Ánh sáng dịu qua kính và tiếng lá dẫn đường. |
| II · Ngột ngạt | Xám xanh `#829596` | Chỉ đèn quét gây nguy hiểm. Nón sáng lạnh, rìa sắc, tiếng động cơ. Máy quay tiến gần khi bị đuổi nhưng luôn thấy đường phía trước. |
| III · Tự do | Xanh lá `#496B41` | Nắng mềm xuyên tán lá. Tiếng chim thay tiếng máy. Máy quay lùi xa. |

**Ba cơ chế cố định** — ① Đi ngang (Z = 0), nhảy, tự bám và leo gờ. ② Đẩy/kéo chậu làm bậc hoặc vật chắn. ③ Nấp sau vật chắn, canh nhịp đèn để vượt khoảng trống.

## Hành trình · Độ khó trên thang 5

| Hồi · Cảnh | Phút | Độ khó | Trải nghiệm theo thứ tự |
| --- | ---: | ---: | --- |
| I · 1. Vườn ươm | 4 | 1 | Tường chặn trái, lá lay bên phải. Học đi, nhảy qua khe rộng 50–60% tầm nhảy, rồi bám gờ viền sáng. Hụt vẫn thử lại ngay. Cuối cảnh xuất hiện hoa đỏ. |
| I · 2. Khu phân loại | 6 | 2 | Đặt tay lên chậu khi đứng sát. Đẩy chậu đến gờ để leo. Ở phòng sau, vết sàn gợi ý kéo chậu ngược về gờ vừa đi qua. Giữ chậu và đích cùng khung hình. |
| II · 3. Nhà kính trung tâm | 7 | 3 | **1′** Từ sau cột, thấy đèn tẩy trắng hoa đỏ. **2′** Canh một đèn chậm để đi giữa hai cột gần nhau. **4′** Kéo chậu tạo chỗ nấp giữa đường, chờ đèn quay đi rồi vượt qua. |
| II · 4. Phòng thanh lọc | 8 | 4–5 | **1′30″** Sau kính, một hình người nhỏ còn vài sợi tóc đen. **3′** Kéo chậu mở lối, đổi phía khi đèn quay đi, đẩy chậu che sáng rồi leo lên bục. **1′30″** Máy lặng dần, lộ khe tường. **2′** Đèn truy đuổi. Chạy, nhảy, leo xen kẽ quãng nghỉ ngắn, không đẩy chậu hay giải đố mới. |
| III · 5. Khu vườn hoang | 3 | 1 | **45″** Qua khe tường, tiếng máy tắt. **75″** Leo qua rễ cây vào vệt nắng. Tóc vẫn đen, hoa vẫn đỏ. **60″** Chim hót, máy quay hé lộ hàng trăm mái vòm trắng. Không thể chết. |

## Kiểm tra khi dựng thử

- **Chống kẹt** — Sàn phẳng, không hố. Khóa xoay và trục Z của chậu. Cho đẩy/kéo từ cùng phía, đủ chỗ đổi bên và hoàn tác trước khi giải xong.
- **Công bằng** — Luôn thấy điểm đáp, vật cản và chỗ nấp tiếp theo. Bước nhảy thường ≤ 85% tầm tối đa. Thử coyote time 0,1 giây và jump buffer 0,12 giây.
- **Đèn** — Dùng `Area3D` và `RayCast3D` kiểm tra vật chắn, khớp vùng phát hiện với hình ảnh. Thử chu kỳ 6–8 rồi 4–6 giây, cảnh báo 0,4–0,6 giây. Tránh chờ lâu.
- **Hồi sinh** — Lưu trước thử thách lớn, chơi lại tối đa 30–45 giây. Khôi phục nhân vật, chậu và nhịp đèn dưới 1 giây (mục tiêu 0,5–0,8 giây).
