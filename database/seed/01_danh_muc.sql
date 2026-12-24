-- ============================================================

-- database/seed/01_danh_muc.sql

-- Dữ liệu mẫu danh mục - Hệ thống quản lý bệnh viện

-- PostgreSQL - chạy bằng DBeaver sau V1__init_schema.sql

--

-- Lưu ý:

-- 1) Chạy trên database mới / các bảng bên dưới đang rỗng.

-- 2) Tài khoản mẫu dùng chung mật khẩu: BenhVien@123

--    Hash BCrypt (cost 10), có thể kiểm tra bằng BCryptPasswordEncoder.

-- 3) Tạo 2.000 bệnh nhân bằng generate_series.

-- 4) Chỉ tạo 4 lô đặc biệt để TV5 sinh được đơn thuốc và TV3 kiểm thử tồn kho/hạn dùng.

-- ============================================================


BEGIN;
TRUNCATE TABLE lo_thuoc, dich_vu_cls, thuoc, nha_cung_cap,
               the_bhyt, benh_nhan, tai_khoan, nhan_vien, vai_tro, khoa_phong
RESTART IDENTITY CASCADE;


-- 1. KHOA_PHONG: có khoa cha, khoa con và khoa Hành chính

INSERT INTO khoa_phong
    (khoa_phong_id, ma_khoa, ten_khoa, loai_khoa, parent_id, is_active)
VALUES
    (1, 'BGD', 'Ban Giám đốc', 'QUAN_TRI', NULL, TRUE),
    (2, 'KHOA_NOI', 'Khoa Nội tổng hợp', 'KHOA_LAM_SANG', NULL, TRUE),
    (3, 'KHOA_NGOAI', 'Khoa Ngoại tổng hợp', 'KHOA_LAM_SANG', NULL, TRUE),
    (4, 'KHOA_NHI', 'Khoa Nhi', 'KHOA_LAM_SANG', NULL, TRUE),
    (5, 'KHOA_XN', 'Khoa Xét nghiệm', 'CAN_LAM_SANG', NULL, TRUE),
    (6, 'KHOA_CDHA', 'Khoa Chẩn đoán hình ảnh', 'CAN_LAM_SANG', NULL, TRUE),
    (7, 'KHOA_DUOC', 'Khoa Dược', 'DUOC', NULL, TRUE),
    (8, 'PHONG_KHAM_NOI', 'Phòng khám Nội 01', 'KHOA_LAM_SANG', 2, TRUE),
    (9, 'PHONG_KHAM_NHI', 'Phòng khám Nhi 01', 'KHOA_LAM_SANG', 4, TRUE),
    (10, 'PHONG_LAY_MAU', 'Phòng lấy mẫu', 'CAN_LAM_SANG', 5, TRUE),
    (11, 'KHOA_HANH_CHINH', 'Khoa Hành chính', 'HANH_CHINH', NULL, TRUE);


-- 2. VAI_TRO

INSERT INTO vai_tro (vai_tro_id, ma_vai_tro, ten_vai_tro, db_role_name)

VALUES

       (1, 'ADMIN', 'Quản trị hệ thống', 'role_admin'),

       (2, 'HANH_CHINH', 'Nhân viên hành chính', 'role_receptionist'),

       (3, 'BAC_SI', 'Bác sĩ', 'role_doctor'),

       (4, 'DUOC_SI', 'Dược sĩ', 'role_pharmacist'),

       (5, 'KTV', 'Kỹ thuật viên', 'role_technician');


-- 3. NHAN_VIEN
INSERT INTO nhan_vien
    (nhan_vien_id, ma_nhan_vien, ho_ten, so_dien_thoai, email, chuc_danh, khoa_phong_id, is_active)
VALUES
    (1, 'NV0001', 'Nguyễn Văn Minh', '0901000001', 'minh.nv@example.test', 'Quản trị viên', 1, TRUE),
    (2, 'NV0002', 'Trần Thị Lan', '0901000002', 'lan.tt@example.test', 'Bác sĩ Nội', 2, TRUE),
    (3, 'NV0003', 'Lê Quang Huy', '0901000003', 'huy.lq@example.test', 'Bác sĩ Ngoại', 3, TRUE),
    (4, 'NV0004', 'Phạm Thu Hà', '0901000004', 'ha.pt@example.test', 'Bác sĩ Nhi', 4, TRUE),
    (5, 'NV0005', 'Đỗ Văn Kiên', '0901000005', 'kien.dv@example.test', 'Dược sĩ', 7, TRUE),
    (6, 'NV0006', 'Vũ Thị Mai', '0901000006', 'mai.vt@example.test', 'Kỹ thuật viên xét nghiệm', 5, TRUE),
    (7, 'NV0007', 'Hoàng Đức Long', '0901000007', 'long.hd@example.test', 'Kỹ thuật viên CĐHA', 6, TRUE),
    (8, 'NV0008', 'Bùi Ngọc Anh', '0901000008', 'anh.bn@example.test', 'Nhân viên tiếp đón', 11, TRUE),
    (9, 'NV0009', 'Đặng Thị Hoa', '0901000009', 'hoa.dt@example.test', 'Thu ngân', 11, TRUE),
    (10, 'NV0010', 'Ngô Tuấn Anh', '0901000010', 'tuananh.nt@example.test', 'Bác sĩ Nội', 8, TRUE),
    (11, 'NV0011', 'Mai Phương Thảo', '0901000011', 'thao.mp@example.test', 'Bác sĩ Nhi', 9, TRUE),
    (12, 'NV0012', 'Trần Văn Đức', '0901000012', 'duc.tv@example.test', 'Kỹ thuật viên lấy mẫu', 10, TRUE);


-- 4. TAI_KHOAN

-- Mật khẩu tất cả tài khoản mẫu: BenhVien@123

INSERT INTO tai_khoan

       (tai_khoan_id, nhan_vien_id, vai_tro_id, ten_dang_nhap, mat_khau_hash, is_active)

VALUES

       (1, 1, 1, 'admin', '$2a$10$6UWanVTTsJU/51/miyAKuOnRztP2xVDRJi.W8c8nkeNPFON6SE4Pi', TRUE),

       (2, 2, 3, 'bacsi.noi', '$2a$10$6UWanVTTsJU/51/miyAKuOnRztP2xVDRJi.W8c8nkeNPFON6SE4Pi', TRUE),

       (3, 3, 3, 'bacsi.ngoai', '$2a$10$6UWanVTTsJU/51/miyAKuOnRztP2xVDRJi.W8c8nkeNPFON6SE4Pi', TRUE),

       (4, 4, 3, 'bacsi.nhi', '$2a$10$6UWanVTTsJU/51/miyAKuOnRztP2xVDRJi.W8c8nkeNPFON6SE4Pi', TRUE),

       (5, 5, 4, 'duocsi', '$2a$10$6UWanVTTsJU/51/miyAKuOnRztP2xVDRJi.W8c8nkeNPFON6SE4Pi', TRUE),

       (6, 6, 5, 'ktv.xetnghiem', '$2a$10$6UWanVTTsJU/51/miyAKuOnRztP2xVDRJi.W8c8nkeNPFON6SE4Pi', TRUE),

       (7, 7, 5, 'ktv.cdha', '$2a$10$6UWanVTTsJU/51/miyAKuOnRztP2xVDRJi.W8c8nkeNPFON6SE4Pi', TRUE),

       (8, 8, 2, 'tiepdon', '$2a$10$6UWanVTTsJU/51/miyAKuOnRztP2xVDRJi.W8c8nkeNPFON6SE4Pi', TRUE),

       (9, 9, 2, 'thungan', '$2a$10$6UWanVTTsJU/51/miyAKuOnRztP2xVDRJi.W8c8nkeNPFON6SE4Pi', TRUE),

       (10, 10, 3, 'bacsi.noi2', '$2a$10$6UWanVTTsJU/51/miyAKuOnRztP2xVDRJi.W8c8nkeNPFON6SE4Pi', TRUE),

       (11, 11, 3, 'bacsi.nhi2', '$2a$10$6UWanVTTsJU/51/miyAKuOnRztP2xVDRJi.W8c8nkeNPFON6SE4Pi', TRUE),

       (12, 12, 5, 'ktv.laymau', '$2a$10$6UWanVTTsJU/51/miyAKuOnRztP2xVDRJi.W8c8nkeNPFON6SE4Pi', TRUE);


-- 5. BENH_NHAN: tạo 200 hồ sơ bệnh nhân đa dạng, không lặp tên đơn điệu, phân bố tự nhiên.
-- CCCD để NULL vì không dùng số định danh thật; UNIQUE cho phép nhiều NULL.

SELECT setseed(0.2026);

WITH bn_gen AS (
    SELECT
        g.i,
        (random() < 0.5) AS is_nam,
        floor(random() * 12)::int + 1 AS ho_idx,
        floor(random() * 10)::int + 1 AS dem_idx,
        floor(random() * 24)::int + 1 AS ten_idx,
        floor(random() * 9)::int + 1 AS pfx_idx,
        floor(random() * 16)::int + 1 AS addr_idx,
        floor(random() * 23000)::int AS birth_off,
        1000000 + floor(random() * 8999999)::int AS phone_tail
    FROM generate_series(1, 200) AS g(i)
)
INSERT INTO benh_nhan
    (ma_benh_nhan, ho_ten, ngay_sinh, gioi_tinh, cccd, so_dien_thoai, dia_chi)
SELECT
    'BN' || lpad(b.i::text, 6, '0'),
    (ARRAY['Nguyễn', 'Trần', 'Lê', 'Phạm', 'Hoàng', 'Huỳnh', 'Phan', 'Vũ', 'Võ', 'Đặng', 'Bùi', 'Đỗ'])[b.ho_idx]
    || ' ' ||
    CASE
        WHEN b.is_nam THEN
            (ARRAY['Văn', 'Quang', 'Đức', 'Minh', 'Hữu', 'Thanh', 'Tuấn', 'Quốc', 'Gia', 'Bảo'])[b.dem_idx]
            || ' ' ||
            (ARRAY['An', 'Bình', 'Cường', 'Dũng', 'Đạt', 'Hải', 'Hiếu', 'Hoàng',
                   'Hùng', 'Huy', 'Khang', 'Khánh', 'Khoa', 'Long', 'Minh', 'Nam',
                   'Nghĩa', 'Phong', 'Phúc', 'Quân', 'Sơn', 'Thành', 'Trung', 'Tuấn'])[b.ten_idx]
        ELSE
            (ARRAY['Thị', 'Thu', 'Ngọc', 'Phương', 'Thanh', 'Minh', 'Hoài', 'Khánh', 'Bảo', 'Thùy'])[b.dem_idx]
            || ' ' ||
            (ARRAY['Anh', 'Chi', 'Dung', 'Giang', 'Hà', 'Hạnh', 'Hằng', 'Hiền',
                   'Hoa', 'Hương', 'Lan', 'Linh', 'Ly', 'Mai', 'My', 'Nga',
                   'Nhi', 'Nhung', 'Oanh', 'Quỳnh', 'Tâm', 'Thảo', 'Trang', 'Vy'])[b.ten_idx]
    END,
    DATE '1955-01-01' + b.birth_off,
    CASE WHEN b.is_nam THEN 'NAM' ELSE 'NU' END,
    NULL,
    (ARRAY['090', '091', '093', '096', '097', '098', '035', '038', '086'])[b.pfx_idx] || lpad(b.phone_tail::text, 7, '0'),
    'Số ' || (10 + ((b.i * 17) % 240))::text || ' ' ||
    (ARRAY[
        'Phố Huế, Hai Bà Trưng, Hà Nội',
        'Đường Cầu Giấy, Cầu Giấy, Hà Nội',
        'Phố Thái Hà, Đống Đa, Hà Nội',
        'Đường Nguyễn Trãi, Thanh Xuân, Hà Nội',
        'Phố Kim Mã, Ba Đình, Hà Nội',
        'Đường Lạc Long Quân, Tây Hồ, Hà Nội',
        'Đường Nguyễn Văn Cừ, Long Biên, Hà Nội',
        'Đường Trần Phú, Hà Đông, Hà Nội',
        'Phố Bạch Mai, Hai Bà Trưng, Hà Nội',
        'Đường Giải Phóng, Hoàng Mai, Hà Nội',
        'Đường Xuân Thủy, Cầu Giấy, Hà Nội',
        'Phố Xã Đàn, Đống Đa, Hà Nội',
        'Đường Phạm Văn Đồng, Bắc Từ Liêm, Hà Nội',
        'Đường Lê Đức Thọ, Nam Từ Liêm, Hà Nội',
        'Đường Lê Lợi, Ngô Quyền, Hải Phòng',
        'Phố Trần Hưng Đạo, TP. Bắc Ninh'
    ])[b.addr_idx]
FROM bn_gen b;


-- 6. THE_BHYT: cấp ngẫu nhiên cho ~68% bệnh nhân trải đều cả 200 hồ sơ (80%/95%/100%, ~12% hết hạn).

INSERT INTO the_bhyt
    (benh_nhan_id, ma_bhyt, muc_huong, tu_ngay, den_ngay, is_active)
SELECT
    bn.benh_nhan_id,
    (CASE WHEN bn.benh_nhan_id % 2 = 0 THEN 'DN4' ELSE 'GD4' END) || lpad((100000000000 + bn.benh_nhan_id * 7919)::text, 12, '0'),
    CASE
        WHEN r_cov < 0.25 THEN 100.00
        WHEN r_cov < 0.55 THEN 95.00
        ELSE 80.00
    END,
    CURRENT_DATE - 365,
    CASE WHEN r_exp < 0.12 THEN CURRENT_DATE - (15 + (bn.benh_nhan_id % 45))::INT
         ELSE CURRENT_DATE + (180 + (bn.benh_nhan_id % 240))::INT
    END,
    TRUE
FROM (
    SELECT benh_nhan_id, random() AS r_has, random() AS r_cov, random() AS r_exp
    FROM benh_nhan
) bn
WHERE bn.r_has < 0.68;
-- 7. NHA_CUNG_CAP

INSERT INTO nha_cung_cap

       (ma_ncc, ten_ncc, so_dien_thoai, dia_chi, is_active)

VALUES

       ('NCC001', 'Công ty Dược Việt An', '0243000001', 'Quận Cầu Giấy, Hà Nội', TRUE),

       ('NCC002', 'Công ty Dược Minh Châu', '0243000002', 'Quận Đống Đa, Hà Nội', TRUE),

       ('NCC003', 'Công ty Thiết bị Y tế Hòa Bình', '02253000003', 'Hải Phòng', TRUE),

       ('NCC004', 'Nhà phân phối Dược Phương Nam', '0283000004', 'Quận 5, TP. Hồ Chí Minh', TRUE),

       ('NCC005', 'Công ty Vật tư Y tế Thành Đạt', '02363000005', 'Đà Nẵng', TRUE);


-- 8. THUOC

INSERT INTO thuoc

       (ma_thuoc, ten_thuoc, hoat_chat, don_vi_tinh, gia_ban, nguong_canh_bao, thuoc_bhyt, is_active)

VALUES

       ('T001', 'Paracetamol 500 mg', 'Paracetamol', 'Viên', 1500, 20, TRUE, TRUE),

       ('T002', 'Amoxicillin 500 mg', 'Amoxicillin', 'Viên', 2500, 30, TRUE, TRUE),

       ('T003', 'Vitamin C 500 mg', 'Axit ascorbic', 'Viên', 1200, 20, FALSE, TRUE),

       ('T004', 'Oresol', 'Glucose và chất điện giải', 'Gói', 5000, 15, FALSE, TRUE),

       ('T005', 'Loratadin 10 mg', 'Loratadin', 'Viên', 1800, 20, TRUE, TRUE),

       ('T006', 'Omeprazol 20 mg', 'Omeprazol', 'Viên', 2200, 20, TRUE, TRUE),

       ('T007', 'Metformin 500 mg', 'Metformin', 'Viên', 1300, 25, TRUE, TRUE),

       ('T008', 'Natri clorid 0,9%', 'Natri clorid', 'Chai', 9000, 10, TRUE, TRUE),

       ('T009', 'Men vi sinh', 'Lợi khuẩn có ích', 'Gói', 6500, 15, FALSE, TRUE),

       ('T010', 'Siro ho thảo dược', 'Cao thảo dược', 'Chai', 32000, 10, FALSE, TRUE),

       ('T011', 'Dung dịch sát khuẩn', 'Povidone iodine', 'Chai', 18000, 10, FALSE, TRUE),

       ('T012', 'Kem bôi ngoài da', 'Hoạt chất bôi da', 'Tuýp', 27000, 10, FALSE, TRUE);
-- 9. DICH_VU_CLS

INSERT INTO dich_vu_cls

       (ma_dich_vu, ten_dich_vu, loai_dich_vu, don_gia, thuoc_bhyt, is_active)

VALUES

       ('CLS001', 'Công thức máu', 'XET_NGHIEM', 120000, TRUE, TRUE),

       ('CLS002', 'Đường huyết mao mạch', 'XET_NGHIEM', 50000, TRUE, TRUE),

       ('CLS003', 'Xét nghiệm chức năng gan', 'XET_NGHIEM', 180000, TRUE, TRUE),

       ('CLS004', 'Xét nghiệm chức năng thận', 'XET_NGHIEM', 160000, TRUE, TRUE),

       ('CLS005', 'Tổng phân tích nước tiểu', 'XET_NGHIEM', 90000, TRUE, TRUE),

       ('CLS006', 'X-quang ngực thẳng', 'CHAN_DOAN_HINH_ANH', 150000, TRUE, TRUE),

       ('CLS007', 'Siêu âm bụng tổng quát', 'CHAN_DOAN_HINH_ANH', 250000, TRUE, TRUE),

       ('CLS008', 'Siêu âm tuyến giáp', 'CHAN_DOAN_HINH_ANH', 220000, TRUE, TRUE),

       ('CLS009', 'Điện tim đồ', 'THAM_DO_CHUC_NANG', 100000, TRUE, TRUE),

       ('CLS010', 'Đo điện não', 'THAM_DO_CHUC_NANG', 350000, FALSE, TRUE),

       ('CLS011', 'Nội soi dạ dày', 'CHAN_DOAN_HINH_ANH', 650000, FALSE, TRUE),

       ('CLS012', 'Đo loãng xương', 'CHAN_DOAN_HINH_ANH', 400000, FALSE, TRUE);


-- 10. LO_THUOC: chỉ tạo 4 lô đặc biệt theo yêu cầu review.

-- T001, T002: lô còn tồn ít (5 và 3 viên).

-- T010, T011: chỉ có lô hết hạn, còn số lượng nhưng không được phép cấp phát.

-- Ngày lô được tính tương đối bằng CURRENT_DATE để dữ liệu luôn phù hợp khi chạy.

INSERT INTO lo_thuoc
    (thuoc_id, so_lo, ngay_san_xuat, han_su_dung, so_luong_ton)
SELECT t.thuoc_id, v.so_lo, v.nsx, v.hsd, v.ton
FROM (VALUES
    ('T001', 'PARA-LOW-01',         CURRENT_DATE - 30,  CURRENT_DATE + 365, 5),
    ('T002', 'AMOX-LOW-01',         CURRENT_DATE - 30,  CURRENT_DATE + 400, 3),
    ('T010', 'SIRO-EXPIRED-01',     CURRENT_DATE - 730, CURRENT_DATE - 365, 40),
    ('T011', 'SATKHUAN-EXPIRED-01', CURRENT_DATE - 700, CURRENT_DATE - 335, 25)
) AS v(ma_thuoc, so_lo, nsx, hsd, ton)
JOIN thuoc t ON t.ma_thuoc = v.ma_thuoc;


-- Đồng bộ sequence cho các bảng đã chèn ID tường minh.

SELECT setval(pg_get_serial_sequence('public.khoa_phong', 'khoa_phong_id'),

                 (SELECT MAX(khoa_phong_id) FROM khoa_phong), TRUE);

SELECT setval(pg_get_serial_sequence('public.vai_tro', 'vai_tro_id'),

                 (SELECT MAX(vai_tro_id) FROM vai_tro), TRUE);

SELECT setval(pg_get_serial_sequence('public.nhan_vien', 'nhan_vien_id'),

                 (SELECT MAX(nhan_vien_id) FROM nhan_vien), TRUE);

SELECT setval(pg_get_serial_sequence('public.tai_khoan', 'tai_khoan_id'),

                 (SELECT MAX(tai_khoan_id) FROM tai_khoan), TRUE);


COMMIT;
-- KIỂM TRA SỐ LƯỢNG DỮ LIỆU

SELECT 'khoa_phong' AS ten_bang, COUNT(*) AS so_ban_ghi FROM khoa_phong

UNION ALL SELECT 'vai_tro', COUNT(*) FROM vai_tro

UNION ALL SELECT 'nhan_vien', COUNT(*) FROM nhan_vien

UNION ALL SELECT 'tai_khoan', COUNT(*) FROM tai_khoan

UNION ALL SELECT 'benh_nhan', COUNT(*) FROM benh_nhan

UNION ALL SELECT 'the_bhyt', COUNT(*) FROM the_bhyt

UNION ALL SELECT 'thuoc', COUNT(*) FROM thuoc

UNION ALL SELECT 'nha_cung_cap', COUNT(*) FROM nha_cung_cap

UNION ALL SELECT 'dich_vu_cls', COUNT(*) FROM dich_vu_cls

UNION ALL SELECT 'lo_thuoc', COUNT(*) FROM lo_thuoc

ORDER BY ten_bang;


-- KIỂM TRA CÁC THUỐC TỒN ÍT / CHỈ CÓ LÔ HẾT HẠN

SELECT t.ma_thuoc, t.ten_thuoc, l.so_lo, l.han_su_dung, l.so_luong_ton

FROM thuoc t

JOIN lo_thuoc l ON l.thuoc_id = t.thuoc_id

WHERE t.ma_thuoc IN ('T001', 'T002', 'T010', 'T011')

ORDER BY t.ma_thuoc, l.han_su_dung;


