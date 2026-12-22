# Kịch bản video demo – DT01 Hệ thống quản lý bệnh viện

Nhóm 1 – Lớp 75DCHT23. Giảng viên hướng dẫn: ThS. NCS Trần Đức Thắng.

| Mục | Nội dung |
|---|---|
| Thời lượng | **Tối đa 7:00** (theo slide 05 của học phần). Kịch bản dự kiến **6:40**, chừa 20 giây dự phòng. |
| Bắt buộc phải thấy | Yêu cầu riêng DT01: (1) kê đơn vượt tồn kho bị chặn, (2) truy lại lịch sử sửa đơn từ bảng audit (JSONB). |
| Khi nào quay | Sau mốc M4 (20/12/2026), khi V1–V10, dữ liệu mẫu, ứng dụng và kiểm thử đã chạy được trên `main`. Quay xong trước hạn nộp cuối 24/12/2026. |
| Nguồn hình | Chỉ quay hệ thống thật của nhóm đang chạy. Không dựng cảnh, không ghép kết quả giả. |
| Nơi lưu file này | `docs/video/kich-ban-video-demo.md` |

---

## 1. Dòng thời gian

| Cảnh | Thời điểm | Dài | Nội dung | Người dẫn | Màn hình |
|---|---|---|---|---|---|
| 1 | 0:00 – 0:15 | 15 giây | Mở đầu: tên đề tài, nhóm | TV1 | Slide bìa |
| 2 | 0:15 – 0:50 | 35 giây | Dựng toàn bộ hệ thống trên máy sạch bằng Docker Compose | TV5 | Terminal |
| 3 | 0:50 – 1:10 | 20 giây | Quy mô dữ liệu mẫu | TV5 | psql |
| 4 | 1:10 – 3:00 | 1 phút 50 | **Yêu cầu riêng 1: kê đơn vượt tồn kho bị chặn** (cả khi kê đồng thời) | TV3 | Giao diện/Swagger + 2 phiên psql |
| 5 | 3:00 – 4:30 | 1 phút 30 | **Yêu cầu riêng 2: truy lại lịch sử sửa đơn từ audit JSONB** | TV3, TV1, TV4 | psql + trang tra lịch sử |
| 6 | 4:30 – 5:10 | 40 giây | Ràng buộc khác: đặt trùng lịch (BR01), hóa đơn thứ hai cho một ca (BR14) | TV2 | Swagger |
| 7 | 5:10 – 5:45 | 35 giây | Chỉ mục: EXPLAIN trước và sau | TV2 | psql |
| 8 | 5:45 – 6:25 | 40 giây | Chạy 16 ca kiểm thử Testcontainers | TV5 | Terminal (tua nhanh) |
| 9 | 6:25 – 6:40 | 15 giây | Kết thúc: repo, tag `final` | TV1 | Slide cuối |

Mỗi thành viên dẫn đúng phần mình làm, để khi vấn đáp cá nhân giải thích được những gì xuất hiện trong video.

---

## 2. Chuẩn bị trước khi quay

### 2.1. Dữ liệu demo cố định

Để quay lại nhiều lần mà kết quả vẫn giống nhau, nhóm cần một script đưa CSDL về đúng trạng thái demo: `docs/video/demo_setup.sql` (TV3 và TV5 viết, chạy được nhiều lần). Script cần tạo hoặc đặt lại:

| Đối tượng | Trạng thái cần có |
|---|---|
| Thuốc `PARA500` (Paracetamol 500 mg) | Tồn khả dụng đúng **5 viên** (dùng cho cảnh 4b) |
| Thuốc `AMOX500` (Amoxicillin 500 mg) | Tồn khả dụng đúng **5 viên** (dùng cho cảnh 4c, kê đồng thời) |
| Bác sĩ 1, bác sĩ 2 | Mỗi người có tài khoản đăng nhập và một ca khám `DANG_KHAM` của bệnh nhân khác nhau |
| Hai ca khám dự phòng | Để quay lại cảnh 4c không phải chạy lại toàn bộ script |
| Khung lịch trống | Một khung (bác sĩ, ngày, ca, số thứ tự) chưa ai đặt, cho cảnh 6 |

Ghi lại các mã cần dùng (`thuoc_id`, `ca_kham_id`, `bac_si_id`, `tai_khoan_id` của hai bác sĩ, `don_thuoc_id`) vào một tờ ghi chú để gõ cho nhanh. Lưu ý `app.current_user_id` là `tai_khoan_id` (cột `audit_log.nguoi_thuc_hien` tham chiếu bảng `tai_khoan`), không phải `nhan_vien_id`. Trong các lệnh dưới đây, chỗ `<…>` là chỗ thay bằng mã thật.

### 2.2. Thiết lập quay

- **Phần mềm quay:** OBS Studio (miễn phí), 1920×1080, 30 khung hình/giây, xuất MP4. Có thể dùng Xbox Game Bar (Windows + G) nếu chỉ quay một cửa sổ.
- **Chữ phải đọc được:** terminal cỡ chữ 20–22; trình duyệt phóng to 125–150%; psql nên bật `\x auto` để bảng dài tự xuống dòng.
- **Hai phiên psql song song:** Windows Terminal tách đôi màn hình bằng Alt + Shift + D, hoặc đặt hai cửa sổ cạnh nhau.
- **Âm thanh:** dùng tai nghe có micro, phòng yên tĩnh; nói chậm, rõ.
- **Bảo mật:** không mở file `.env` trên màn hình, không quay mật khẩu. Tắt thông báo Zalo, Messenger, email trước khi quay.
- **Quay từng cảnh riêng**, mỗi cảnh một file, để cảnh nào hỏng thì quay lại cảnh đó.

---

## 3. Chi tiết từng cảnh

### Cảnh 1 – Mở đầu (0:00 – 0:15) – TV1

**Màn hình:** slide 1 trong `slide-bao-ve-DT01.html`.

**Lời dẫn:**
> Em chào thầy. Nhóm 1 lớp 75DCHT23 xin trình bày video demo đề tài DT01 – Hệ thống quản lý bệnh viện. Video tập trung vào hai yêu cầu riêng: chặn kê đơn vượt tồn kho, và truy lại lịch sử sửa đơn từ bảng audit JSONB.

### Cảnh 2 – Dựng hệ thống trên máy sạch (0:15 – 0:50) – TV5

**Màn hình:** terminal. Đoạn chờ build **tua nhanh ×8**, ghi chữ “tua nhanh” ở góc.

```bash
git clone https://github.com/nguyenvananh09112006-hue/hospital-db-dt01.git
cd hospital-db-dt01
cp .env.example .env
docker compose up -d --build
docker compose ps
```

Sau đó cho thấy Flyway đã chạy đủ migration (tên container, tài khoản, tên CSDL đổi theo `docker-compose.yml` bản cuối):

```bash
docker exec -it hospital_postgres psql -U postgres -d hospital \
  -c "SELECT version, description, success FROM flyway_schema_history ORDER BY installed_rank;"
```

**Phải thấy:** các container ở trạng thái chạy (healthy); V1 đến V10 có `success = t`.

**Lời dẫn:**
> Trên máy chỉ có Git và Docker, nhóm clone repo, tạo file môi trường từ file mẫu và chạy docker compose. Một lệnh dựng CSDL kèm vai trò, chạy toàn bộ migration từ V1 đến V10, nạp dữ liệu mẫu và khởi động ứng dụng.

### Cảnh 3 – Dữ liệu mẫu (0:50 – 1:10) – TV5

```sql
SELECT 'benh_nhan' AS bang, count(*) FROM benh_nhan
UNION ALL SELECT 'ca_kham', count(*) FROM ca_kham
UNION ALL SELECT 'lich_hen', count(*) FROM lich_hen
UNION ALL SELECT 'chi_tiet_don_thuoc', count(*) FROM chi_tiet_don_thuoc;
```

**Phải thấy:** `ca_kham` ≥ 10.000; bảng dùng để đo hiệu năng ≥ 100.000.

**Lời dẫn:**
> Dữ liệu mẫu sinh bằng script, chạy lại được, không dùng dữ liệu cá nhân thật. Bảng ca khám có … dòng, bảng chi tiết đơn thuốc có … dòng. *(đọc đúng số trên màn hình)*

### Cảnh 4 – Yêu cầu riêng 1: kê đơn vượt tồn kho bị chặn (1:10 – 3:00) – TV3

**4a. Tồn khả dụng ban đầu (15 giây)**

```sql
SELECT ma_thuoc, ten_thuoc, fn_ton_kha_dung(thuoc_id) AS ton_kha_dung
FROM thuoc WHERE ma_thuoc IN ('PARA500', 'AMOX500');
```

> Paracetamol và Amoxicillin đều chỉ còn 5 viên khả dụng.

**4b. Kê qua ứng dụng (30 giây)**

1. Đăng nhập bác sĩ 1 trên giao diện (hoặc Swagger `POST /api/don-thuoc`), kê **4 viên Paracetamol** → thành công.
2. Đăng nhập bác sĩ 2, kê **4 viên Paracetamol** cho bệnh nhân khác → **HTTP 409**, thông báo của trigger dạng “BR03: Thuốc … chỉ còn 1 đơn vị khả dụng”.

> Bác sĩ 1 kê 4 viên thành công. Bác sĩ 2 kê thêm 4 viên thì bị chặn, vì chỉ còn 1 viên. Lỗi này do trigger trong CSDL phát ra; ứng dụng chỉ chuyển thành mã 409.

**4c. Kê đồng thời bằng hai phiên psql (55 giây)**

Đặt hai phiên cạnh nhau. Chữ ký `sp_ke_don` theo bản TV3 cài đặt trong V3; sửa lệnh dưới đây cho khớp nếu khác.

Phiên 1 (bác sĩ 1) – chạy đến trước `COMMIT`:

```sql
BEGIN;
SET LOCAL ROLE role_doctor;
SET LOCAL app.current_user_id = '<tai_khoan_id của bác sĩ 1>';
CALL sp_ke_don(<ca_kham_1>, <bac_si_1>,
  '[{"thuoc_id": <amox>, "so_luong": 4, "lieu_dung": "1 viên/lần", "so_ngay_dung": 2, "cach_dung": "Uống sau ăn"}]');
-- chưa COMMIT
```

Phiên 2 (bác sĩ 2) – chạy lệnh tương tự với `<ca_kham_2>`, `<bac_si_2>`. **Phải thấy phiên 2 đứng chờ.**

Quay lại phiên 1:

```sql
COMMIT;
```

**Phải thấy:** phiên 2 hết chờ và báo lỗi BR03.

> Hai bác sĩ cùng kê 4 viên Amoxicillin khi chỉ còn 5 viên. Phiên 2 phải chờ vì trigger đã khóa dòng thuốc bằng FOR UPDATE. Khi phiên 1 commit, phiên 2 tính lại, thấy chỉ còn 1 viên và bị chặn. Nếu không có khóa này, cả hai cùng qua kiểm tra và tổng kê sẽ là 8 viên.

**4d. Tồn không âm (10 giây)**

```sql
SELECT fn_ton_kha_dung(<amox>) AS ton_kha_dung;
```

> Tồn khả dụng còn 1, không âm.

### Cảnh 5 – Yêu cầu riêng 2: truy lại lịch sử sửa đơn (3:00 – 4:30)

**5a. Sửa đơn (20 giây) – TV3.** Ưu tiên sửa qua giao diện. Nếu giao diện chưa có chức năng sửa, dùng psql:

```sql
BEGIN;
SET LOCAL ROLE role_doctor;
SET LOCAL app.current_user_id = '<tai_khoan_id của bác sĩ 1>';
UPDATE chi_tiet_don_thuoc SET so_luong = 2 WHERE chi_tiet_dt_id = <id chi tiết>;
UPDATE chi_tiet_don_thuoc SET lieu_dung = '1 viên x 3 lần/ngày' WHERE chi_tiet_dt_id = <id chi tiết>;
COMMIT;
```

> Bác sĩ 1 giảm số lượng từ 4 xuống 2 và đổi liều dùng. Ứng dụng không ghi nhật ký; trigger trong CSDL tự ghi.

**5b. Truy lại bằng hàm và JSONB (30 giây) – TV3**

```sql
SELECT * FROM fn_lich_su_don(<don_thuoc_id>);

SELECT thoi_diem, nguoi_thuc_hien, hanh_dong,
       jsonb_pretty(data_changes -> 'changed') AS thay_doi
FROM audit_log
WHERE ten_bang = 'chi_tiet_don_thuoc'
ORDER BY thoi_diem DESC
LIMIT 3;
```

**Phải thấy:** đúng người sửa (bác sĩ 1), thời điểm, trường `so_luong` cũ 4 mới 2, trường `lieu_dung` cũ và mới.

> Hàm fn_lich_su_don trả từng thay đổi: ai sửa, lúc nào, trường nào, giá trị cũ và mới. Cột data_changes lưu dạng JSONB gồm dòng cũ, dòng mới và riêng các trường thay đổi.

**5c. Trang tra lịch sử trên giao diện (20 giây) – TV1**

Đăng nhập quản trị viên, mở trang lịch sử sửa đơn (`GET /api/don-thuoc/{id}/lich-su`), nhập mã đơn vừa sửa.

> Quản trị viên tra lại lịch sử ngay trên giao diện, dữ liệu lấy từ cùng hàm fn_lich_su_don.

**5d. Nhật ký không sửa, xóa được (20 giây) – TV4**

```sql
SET ROLE role_doctor;
UPDATE audit_log SET nguoi_thuc_hien = 1;   -- phải báo permission denied
DELETE FROM audit_log;                      -- phải báo permission denied
RESET ROLE;
```

> Không vai trò nghiệp vụ nào có quyền sửa hoặc xóa bảng audit_log, nên lịch sử sửa đơn không bị xóa dấu vết.

### Cảnh 6 – Ràng buộc khác (4:30 – 5:10) – TV2

1. Swagger `POST /api/lich-hen`: đặt một khung lịch trống → thành công; đặt lại đúng khung đó → **HTTP 409** (BR01, chỉ mục duy nhất có điều kiện).
2. Swagger `POST /api/hoa-don`: lập hóa đơn lần hai cho cùng một ca khám đã có hóa đơn hiệu lực → bị chặn (BR14).

> Đặt trùng lịch bác sĩ bị chỉ mục duy nhất có điều kiện chặn; lịch đã hủy thì không chiếm chỗ. Một ca khám chỉ có tối đa một hóa đơn còn hiệu lực.

### Cảnh 7 – Chỉ mục và hiệu năng (5:10 – 5:45) – TV2

Mở file kết quả đo **trước** khi tạo chỉ mục đã lưu trong `database/performance/` (ví dụ `q01_truoc.txt`), rồi chạy trực tiếp bản **sau**:

```sql
EXPLAIN (ANALYZE, BUFFERS)
<câu Q01 trong database/queries.sql>;
```

**Phải thấy:** kế hoạch trước là Seq Scan, sau là Index Scan hoặc Bitmap Index Scan; thời gian giảm. *(đọc đúng số trên màn hình)*

> Trước khi có chỉ mục composite trên lịch hẹn, truy vấn Q01 quét toàn bảng mất … mili giây. Sau khi có chỉ mục, PostgreSQL dùng Index Scan, còn … mili giây.

### Cảnh 8 – Kiểm thử (5:45 – 6:25) – TV5

```bash
cd app
./mvnw test
```

Tua nhanh đoạn chạy, dừng ở dòng tổng kết. **Phải thấy:** `Tests run: …, Failures: 0, Errors: 0` và `BUILD SUCCESS`.

> Mỗi lần chạy kiểm thử, Testcontainers dựng một PostgreSQL 18 thật và chạy toàn bộ migration. 16 ca kiểm thử, trong đó nhiều ca cố ý vi phạm ràng buộc, đều đạt.

### Cảnh 9 – Kết thúc (6:25 – 6:40) – TV1

**Màn hình:** slide 19 (repo, tag `final`).

> Mã nguồn đầy đủ ở repo GitHub của nhóm, tag final. Em cảm ơn thầy đã theo dõi.

---

## 4. Dựng và xuất video

1. Ghép 9 cảnh theo thứ tự bằng CapCut, Clipchamp (có sẵn trên Windows 11) hoặc DaVinci Resolve.
2. Đoạn chờ (build Docker, chạy kiểm thử) tua nhanh ×4 đến ×8, ghi chữ “tua nhanh” ở góc màn hình.
3. Thêm tiêu đề nhỏ ở góc mỗi cảnh, ví dụ “Yêu cầu riêng 1 – BR03”, để thầy biết đang xem phần nào.
4. Có thể thêm phụ đề cho lời dẫn (CapCut tự tạo phụ đề tiếng Việt, cần soát lại chính tả).
5. Xuất MP4, H.264, 1920×1080, 30 khung hình/giây. Tên file: `DT01_Nhom1_VideoDemo.mp4`.
6. **Kiểm tra thời lượng ≤ 7:00.** Nếu dài hơn, cắt bớt cảnh 6 hoặc cảnh 7 trước; không cắt cảnh 4 và cảnh 5.
7. Tải lên YouTube ở chế độ “Không công khai” hoặc Google Drive (quyền “Bất kỳ ai có đường liên kết đều xem được”). Không đẩy file video vào repo.
8. Dán đường dẫn vào `README.md`, slide 19 và báo cáo.

## 5. Phân công

| Thành viên | Việc |
|---|---|
| TV5 – Đinh Tuấn Cường | Chuẩn bị máy quay, script `demo_setup.sql` (cùng TV3); quay cảnh 2, 3, 8; dựng và xuất video |
| TV3 – Lương Tiến Dũng | Quay và dẫn cảnh 4, 5a, 5b |
| TV1 – Nguyễn Vân Anh | Dẫn cảnh 1, 5c, 9; duyệt bản dựng cuối, dán đường dẫn |
| TV2 – Nguyễn Thị Thùy Dung | Quay và dẫn cảnh 6, 7 |
| TV4 – Phùng Thị Minh Ánh | Quay và dẫn cảnh 5d; kiểm tra không lộ mật khẩu trong video |

## 6. Kiểm tra trước khi nộp

- [ ] Thời lượng ≤ 7:00
- [ ] Thấy rõ kê vượt tồn bị chặn, cả qua ứng dụng (409) lẫn khi kê đồng thời (phiên 2 chờ rồi bị chặn)
- [ ] Thấy rõ lịch sử sửa đơn: người sửa, thời điểm, giá trị cũ và mới, lấy từ `audit_log` JSONB
- [ ] Chữ trên terminal và trình duyệt đọc được khi xem toàn màn hình
- [ ] Lời dẫn nghe rõ, không lẫn tiếng ồn
- [ ] Không lộ file `.env`, mật khẩu, thông báo cá nhân
- [ ] Đường dẫn mở được trong cửa sổ ẩn danh (chưa đăng nhập)
- [ ] Đường dẫn đã có trong `README.md`, slide 19 và báo cáo

## 7. Dùng cho buổi bảo vệ

Buổi bảo vệ có 10 phút demo trực tiếp. Nhóm demo theo đúng thứ tự cảnh 2 → 8 ở trên, thêm phần sao lưu – phục hồi sau khi xóa nhầm (TV4) nếu còn thời gian. Mở sẵn video trên máy: nếu demo trực tiếp gặp lỗi (mất mạng, Docker không lên), phát video thay thế.
