-- =====================================================================
-- V8 – View hàng đợi bác sĩ và báo cáo doanh thu tháng
-- Người viết: TV1 – Nguyễn Vân Anh (Issue #31)
-- Gồm:
--   1. v_hang_doi_bac_si : lọc hàng ca khám chờ/đang khám của bác sĩ đang đăng nhập (UC06, BR12)
--   2. v_doanh_thu_thang : tổng hợp doanh thu hóa đơn đã thanh toán theo tháng và khoa
-- Phụ thuộc: V1 (ca_kham, tai_khoan, benh_nhan, khoa_phong, lich_hen, hoa_don)
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. View hàng đợi bác sĩ (phục vụ UC06 và BR12)
--    - Biến phiên app.current_user_id lưu tai_khoan_id của người đăng nhập,
--      nên nối sang tai_khoan để ánh xạ sang nhan_vien_id (= ca_kham.bac_si_id).
--    - NULLIF(..., '')::BIGINT đảm bảo khi chưa thiết lập biến phiên sẽ trả
--      về 0 dòng thay vì lỗi ép kiểu.
--    - security_barrier = true ngăn rò rỉ dữ liệu của bác sĩ khác.
--    - LEFT JOIN lich_hen để bệnh nhân khám trực tiếp không hẹn vẫn hiện.
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_hang_doi_bac_si
WITH (security_barrier = true) AS
SELECT
    ck.ca_kham_id,
    ck.ma_ca_kham,
    ck.trang_thai,
    lh.ngay_kham,
    lh.ca_kham          AS buoi_kham,
    lh.so_thu_tu,
    ck.thoi_gian_kham,
    kp.ma_khoa,
    kp.ten_khoa,
    bn.benh_nhan_id,
    bn.ma_benh_nhan,
    bn.ho_ten           AS ten_benh_nhan,
    bn.ngay_sinh,
    bn.gioi_tinh
FROM ca_kham ck
JOIN tai_khoan tk
  ON tk.nhan_vien_id = ck.bac_si_id
 AND tk.tai_khoan_id = NULLIF(current_setting('app.current_user_id', true), '')::BIGINT
 AND tk.is_active = TRUE
JOIN benh_nhan bn
  ON bn.benh_nhan_id = ck.benh_nhan_id
JOIN khoa_phong kp
  ON kp.khoa_phong_id = ck.khoa_phong_id
LEFT JOIN lich_hen lh
  ON lh.lich_hen_id = ck.lich_hen_id
WHERE ck.trang_thai IN ('CHO_KHAM', 'DANG_KHAM')
ORDER BY
    CASE ck.trang_thai WHEN 'DANG_KHAM' THEN 1 ELSE 2 END,
    lh.so_thu_tu NULLS LAST,
    ck.thoi_gian_kham;

COMMENT ON VIEW v_hang_doi_bac_si IS
    'Hàng đợi ca khám (CHO_KHAM, DANG_KHAM) của bác sĩ đang đăng nhập qua app.current_user_id (UC06, BR12).';

-- ---------------------------------------------------------------------
-- 2. View báo cáo doanh thu theo tháng và khoa
--    Chỉ tổng hợp hóa đơn đã thanh toán (trang_thai = DA_THANH_TOAN).
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_doanh_thu_thang AS
SELECT
    date_trunc('month', COALESCE(hd.ngay_thanh_toan, hd.ngay_lap))::DATE AS thang,
    kp.khoa_phong_id,
    kp.ma_khoa,
    kp.ten_khoa,
    COUNT(hd.hoa_don_id)        AS so_hoa_don,
    SUM(hd.tien_kham)           AS tong_tien_kham,
    SUM(hd.tien_cls)            AS tong_tien_cls,
    SUM(hd.tien_thuoc)          AS tong_tien_thuoc,
    SUM(hd.bhyt_chi_tra)        AS tong_bhyt_chi_tra,
    SUM(hd.tong_tien)           AS tong_doanh_thu
FROM hoa_don hd
JOIN ca_kham ck
  ON ck.ca_kham_id = hd.ca_kham_id
JOIN khoa_phong kp
  ON kp.khoa_phong_id = ck.khoa_phong_id
WHERE hd.trang_thai = 'DA_THANH_TOAN'
GROUP BY
    date_trunc('month', COALESCE(hd.ngay_thanh_toan, hd.ngay_lap))::DATE,
    kp.khoa_phong_id,
    kp.ma_khoa,
    kp.ten_khoa
ORDER BY thang DESC, tong_doanh_thu DESC;

COMMENT ON VIEW v_doanh_thu_thang IS
    'Doanh thu hóa đơn đã thanh toán tổng hợp theo tháng và khoa.';
