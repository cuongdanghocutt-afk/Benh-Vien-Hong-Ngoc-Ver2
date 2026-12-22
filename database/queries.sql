-- =====================================================================
-- DT01 – Hệ thống quản lý bệnh viện: 20 truy vấn nghiệp vụ (Q01 – Q20)
-- Nhóm 1 – Lớp 75DCHT23
--
-- Mỗi câu ghi: số thứ tự, câu hỏi nghiệp vụ, người viết, kỹ thuật.
-- Chạy trên dữ liệu mẫu (database/seed). Các câu có "hôm nay / tuần này /
-- tháng này" tính theo múi giờ của phiên làm việc, nên chạy trước:
--     SET TIME ZONE 'Asia/Ho_Chi_Minh';
-- =====================================================================
--
-- BẢNG ĐỐI CHIẾU 7 KỸ THUẬT BẮT BUỘC (yêu cầu chung, hạng mục 7)
-- ---------------------------------------------------------------------
--  #  Kỹ thuật                              Truy vấn dùng
--  1  JOIN từ 3 bảng trở lên                Q01, Q14 (thêm Q17, Q18)
--  2  OUTER JOIN                            Q04, Q05, Q17
--  3  GROUP BY + HAVING                     Q02, Q13
--  4  Truy vấn con tương quan               Q08, Q11
--  5  CTE và CTE đệ quy                     Q19 (CTE), Q06 (WITH RECURSIVE)
--  6  Window function                       Q09 (RANK), Q16 (SUM OVER), Q19 (LAG)
--  7  Phép chia / NOT EXISTS                Q15 (phép chia), Q03 (NOT EXISTS)
-- ---------------------------------------------------------------------
--
-- DANH SÁCH 20 TRUY VẤN
-- ---------------------------------------------------------------------
--  Q01  TV1  JOIN ≥ 3 bảng     Lịch hẹn hôm nay của từng bác sĩ
--  Q02  TV1  GROUP BY + HAVING Khoa có hơn N ca khám hoàn thành trong tháng
--  Q03  TV1  NOT EXISTS        Bệnh nhân đã có hồ sơ nhưng chưa từng khám
--  Q04  TV1  LEFT JOIN         Số ca khám tuần này của mọi bác sĩ (kể cả 0 ca)
--  Q05  TV2  LEFT JOIN         Bệnh nhân kèm thẻ BHYT còn hiệu lực
--  Q06  TV2  CTE đệ quy        Cây khoa – phòng kèm cấp độ
--  Q07  TV2  GROUP BY          Số bệnh nhân theo nhóm tuổi và giới tính
--  Q08  TV2  Con tương quan    Bệnh nhân khám nhiều hơn mức trung bình
--  Q09  TV3  Window (RANK)     Xếp hạng thuốc được kê nhiều nhất theo tháng
--  Q10  TV3  Hàm               Tồn khả dụng từng thuốc, cảnh báo sắp hết
--  Q11  TV3  Con tương quan    Ca khám có tiền thuốc cao hơn TB của cùng bác sĩ
--  Q12  TV3  JSONB             Đơn bị sửa số lượng trong tuần (cũ/mới)
--  Q13  TV4  GROUP BY + HAVING Thuốc có tồn còn hạn dưới ngưỡng cảnh báo
--  Q14  TV4  JOIN ≥ 3 bảng     Lô hết hạn trong 30 ngày tới (FEFO)
--  Q15  TV4  Phép chia         Nhà cung cấp đã cung cấp mọi thuốc BHYT
--  Q16  TV4  Window (SUM OVER) Số lượng nhập lũy kế theo tháng
--  Q17  TV5  OUTER JOIN        Bác sĩ có lịch trực nhưng không có lịch hẹn
--  Q18  TV5  GROUP BY ROLLUP   Doanh thu theo tháng và khoa, có dòng tổng
--  Q19  TV5  CTE + LAG         Doanh thu tháng so với tháng trước
--  Q20  TV5  GROUP BY          Tỉ lệ lịch hẹn bị hủy theo bác sĩ
-- ---------------------------------------------------------------------
-- Ai đổi kỹ thuật của câu mình viết thì sửa luôn hai bảng trên.
-- Mỗi người chỉ viết trong phần của mình để tránh xung đột khi merge.
-- =====================================================================


-- =====================================================================
-- PHẦN TV1 (Q01 – Q04) – Nguyễn Vân Anh
-- =====================================================================

-- Q01. Hôm nay mỗi bác sĩ có những lịch hẹn nào (bệnh nhân, khoa, ca, số thứ tự)?
-- Người viết: TV1 – Nguyễn Vân Anh | Kỹ thuật: JOIN ≥ 3 bảng
--   (lich_hen, benh_nhan, nhan_vien, khoa_phong)
SELECT
    nv.ma_nhan_vien,
    nv.ho_ten       AS bac_si,
    kp.ten_khoa,
    lh.ca_kham,
    lh.so_thu_tu,
    bn.ma_benh_nhan,
    bn.ho_ten       AS benh_nhan,
    lh.trang_thai
FROM lich_hen lh
JOIN benh_nhan  bn ON bn.benh_nhan_id  = lh.benh_nhan_id
JOIN nhan_vien  nv ON nv.nhan_vien_id  = lh.bac_si_id
JOIN khoa_phong kp ON kp.khoa_phong_id = lh.khoa_phong_id
WHERE lh.ngay_kham = CURRENT_DATE
  AND lh.trang_thai <> 'DA_HUY'
ORDER BY
    nv.ho_ten,
    CASE lh.ca_kham WHEN 'SANG' THEN 1 WHEN 'CHIEU' THEN 2 ELSE 3 END,
    lh.so_thu_tu;

-- Q02. Những khoa nào có hơn 10 ca khám hoàn thành trong tháng này?
-- Người viết: TV1 – Nguyễn Vân Anh | Kỹ thuật: GROUP BY + HAVING
--   N = 10: đổi số ở dòng HAVING khi cần.
--   Lọc theo khoảng thời gian (>= đầu tháng, < đầu tháng sau) để dùng được chỉ mục.
SELECT
    kp.ma_khoa,
    kp.ten_khoa,
    COUNT(*) AS so_ca_hoan_thanh
FROM ca_kham ck
JOIN khoa_phong kp ON kp.khoa_phong_id = ck.khoa_phong_id
WHERE ck.trang_thai = 'HOAN_THANH'
  AND ck.thoi_gian_kham >= date_trunc('month', CURRENT_DATE)
  AND ck.thoi_gian_kham <  date_trunc('month', CURRENT_DATE) + INTERVAL '1 month'
GROUP BY kp.khoa_phong_id, kp.ma_khoa, kp.ten_khoa
HAVING COUNT(*) > 10
ORDER BY so_ca_hoan_thanh DESC;

-- Q03. Bệnh nhân nào đã có hồ sơ nhưng chưa từng có ca khám nào?
-- Người viết: TV1 – Nguyễn Vân Anh | Kỹ thuật: NOT EXISTS
--   (lễ tân dùng để gọi nhắc bệnh nhân đăng ký mà chưa đến khám)
SELECT
    bn.ma_benh_nhan,
    bn.ho_ten,
    bn.so_dien_thoai,
    bn.ngay_tao::date AS ngay_dang_ky
FROM benh_nhan bn
WHERE NOT EXISTS (
    SELECT 1
    FROM ca_kham ck
    WHERE ck.benh_nhan_id = bn.benh_nhan_id
)
ORDER BY bn.ngay_tao;

-- Q04. Tuần này mỗi bác sĩ đã có bao nhiêu ca khám (kể cả bác sĩ chưa có ca nào)?
-- Người viết: TV1 – Nguyễn Vân Anh | Kỹ thuật: OUTER JOIN (LEFT JOIN) + GROUP BY
--   Điều kiện của ca_kham đặt trong ON, không đặt trong WHERE: nếu đặt trong
--   WHERE, các bác sĩ 0 ca bị loại và LEFT JOIN trở thành INNER JOIN.
--   COUNT(ck.ca_kham_id) đếm 0 cho bác sĩ không có ca (COUNT(*) sẽ ra 1).
SELECT
    nv.ma_nhan_vien,
    nv.ho_ten  AS bac_si,
    kp.ten_khoa,
    COUNT(ck.ca_kham_id)                                        AS so_ca_tuan_nay,
    COUNT(ck.ca_kham_id) FILTER (WHERE ck.trang_thai = 'HOAN_THANH') AS so_ca_hoan_thanh
FROM nhan_vien nv
JOIN tai_khoan  tk ON tk.nhan_vien_id  = nv.nhan_vien_id
JOIN vai_tro    vt ON vt.vai_tro_id    = tk.vai_tro_id
JOIN khoa_phong kp ON kp.khoa_phong_id = nv.khoa_phong_id
LEFT JOIN ca_kham ck
       ON ck.bac_si_id = nv.nhan_vien_id
      AND ck.trang_thai <> 'DA_HUY'
      AND ck.thoi_gian_kham >= date_trunc('week', CURRENT_DATE)
      AND ck.thoi_gian_kham <  date_trunc('week', CURRENT_DATE) + INTERVAL '7 days'
WHERE vt.ma_vai_tro = 'BAC_SI'
  AND nv.is_active
GROUP BY nv.nhan_vien_id, nv.ma_nhan_vien, nv.ho_ten, kp.ten_khoa
ORDER BY so_ca_tuan_nay DESC, nv.ho_ten;


-- =====================================================================
-- PHẦN TV2 (Q05 – Q08) – Nguyễn Thị Thùy Dung
-- =====================================================================

-- Q05. Danh sách bệnh nhân và thẻ BHYT còn hiệu lực,
-- kể cả bệnh nhân không có thẻ BHYT?
-- Người viết: TV2 – Nguyễn Thị Thùy Dung | Kỹ thuật: LEFT JOIN

SELECT
    bn.benh_nhan_id,
    bn.ma_benh_nhan,
    bn.ho_ten,
    bhyt.ma_bhyt,
    bhyt.muc_huong,
    bhyt.tu_ngay,
    bhyt.den_ngay
FROM benh_nhan bn
LEFT JOIN the_bhyt bhyt
    ON bn.benh_nhan_id = bhyt.benh_nhan_id
    AND bhyt.is_active = TRUE
    AND CURRENT_DATE BETWEEN bhyt.tu_ngay AND bhyt.den_ngay
ORDER BY bn.benh_nhan_id;


-- =========================================================


-- Q06. Hiển thị cây khoa/phòng từ khoa gốc đến các phòng con,
-- kèm theo cấp độ của từng khoa/phòng?
-- Người viết: TV2 – Nguyễn Thị Thùy Dung | Kỹ thuật: WITH RECURSIVE

WITH RECURSIVE cay_khoa_phong AS (
    -- Truy vấn gốc: lấy các khoa/phòng không có cấp cha
    SELECT
        khoa_phong_id,
        ma_khoa,
        ten_khoa,
        parent_id,
        0 AS cap_do
    FROM khoa_phong
    WHERE parent_id IS NULL

    UNION ALL

    -- Truy vấn đệ quy: tìm các khoa/phòng con
    SELECT
        kp.khoa_phong_id,
        kp.ma_khoa,
        kp.ten_khoa,
        kp.parent_id,
        cay.cap_do + 1
    FROM khoa_phong kp
    JOIN cay_khoa_phong cay
        ON kp.parent_id = cay.khoa_phong_id
)

SELECT
    khoa_phong_id,
    ma_khoa,
    ten_khoa,
    parent_id,
    cap_do
FROM cay_khoa_phong
ORDER BY cap_do, khoa_phong_id;


-- =========================================================


-- Q07. Thống kê số lượng bệnh nhân theo nhóm tuổi và giới tính?
-- Người viết: TV2 – Nguyễn Thị Thùy Dung | Kỹ thuật: GROUP BY, CASE WHEN

WITH thong_ke_tuoi AS (
    SELECT
        benh_nhan_id,
        gioi_tinh,
        EXTRACT(YEAR FROM AGE(CURRENT_DATE, ngay_sinh))::INT AS tuoi
    FROM benh_nhan
),

phan_nhom_tuoi AS (
    SELECT
        benh_nhan_id,
        gioi_tinh,

               CASE
            WHEN tuoi < 18 THEN 'Dưới 18 tuổi'
            WHEN tuoi BETWEEN 18 AND 35 THEN '18 – 35 tuổi'
            WHEN tuoi BETWEEN 36 AND 60 THEN '36 – 60 tuổi'
            ELSE 'Trên 60 tuổi'
        END AS nhom_tuoi,

        CASE
            WHEN tuoi < 18 THEN 1
            WHEN tuoi BETWEEN 18 AND 35 THEN 2
            WHEN tuoi BETWEEN 36 AND 60 THEN 3
            ELSE 4
        END AS thu_tu_nhom

    FROM thong_ke_tuoi
)

SELECT
    nhom_tuoi,
    gioi_tinh,
    COUNT(*) AS so_benh_nhan
FROM phan_nhom_tuoi
GROUP BY
    nhom_tuoi,
    thu_tu_nhom,
    gioi_tinh
ORDER BY
    thu_tu_nhom,
    gioi_tinh;


-- =========================================================


-- Q08. Tìm những bệnh nhân có số lần khám lớn hơn số lần khám
-- trung bình của tất cả bệnh nhân?
-- Người viết: TV2 – Nguyễn Thị Thùy Dung | Kỹ thuật: Subquery có tương quan

SELECT
    bn.benh_nhan_id,
    bn.ma_benh_nhan,
    bn.ho_ten,
    (
        SELECT COUNT(*)
        FROM ca_kham ck
        WHERE ck.benh_nhan_id = bn.benh_nhan_id
          AND ck.trang_thai <> 'DA_HUY'
    ) AS so_lan_kham
FROM benh_nhan bn
WHERE
    (
        SELECT COUNT(*)
        FROM ca_kham ck
        WHERE ck.benh_nhan_id = bn.benh_nhan_id
          AND ck.trang_thai <> 'DA_HUY'
    )
    >
    (
        SELECT AVG(thong_ke.so_lan_kham)
        FROM (
            SELECT
                bn2.benh_nhan_id,
                COUNT(ck2.ca_kham_id) AS so_lan_kham
            FROM benh_nhan bn2
            LEFT JOIN ca_kham ck2
                ON bn2.benh_nhan_id = ck2.benh_nhan_id
               AND ck2.trang_thai <> 'DA_HUY'
            GROUP BY bn2.benh_nhan_id
        ) AS thong_ke
    )
ORDER BY so_lan_kham DESC;



-- =====================================================================
-- PHẦN TV3 (Q09 – Q12) – Lương Tiến Dũng
-- =====================================================================
-- Q09. Mỗi tháng, 5 thuốc nào được kê nhiều nhất (theo tổng số lượng kê)?
-- Người viết: TV3 – Lương Tiến Dũng | Kỹ thuật: Window function RANK() OVER (PARTITION BY tháng)
--   Bỏ đơn DA_HUY. RANK cho các thuốc bằng tổng cùng hạng, nên một tháng có thể
--   ra hơn 5 dòng khi có đồng hạng ở hạng 5.
WITH thang_thuoc AS (
    SELECT date_trunc('month', d.ngay_ke)::DATE AS thang,
           t.thuoc_id, t.ma_thuoc, t.ten_thuoc,
           SUM(ct.so_luong) AS tong_so_luong
    FROM chi_tiet_don_thuoc ct
    JOIN don_thuoc d ON d.don_thuoc_id = ct.don_thuoc_id
    JOIN thuoc t     ON t.thuoc_id     = ct.thuoc_id
    WHERE d.trang_thai <> 'DA_HUY'
    GROUP BY date_trunc('month', d.ngay_ke), t.thuoc_id, t.ma_thuoc, t.ten_thuoc
)
SELECT thang, hang, ma_thuoc, ten_thuoc, tong_so_luong
FROM (
    SELECT tt.*,
           RANK() OVER (PARTITION BY tt.thang ORDER BY tt.tong_so_luong DESC) AS hang
    FROM thang_thuoc tt
) x
WHERE hang <= 5
ORDER BY thang DESC, hang, ten_thuoc;

-- Q10. Tồn khả dụng của từng thuốc là bao nhiêu, thuốc nào đã hết hoặc sắp hết?
-- Người viết: TV3 – Lương Tiến Dũng | Kỹ thuật: Gọi hàm fn_ton_kha_dung qua LATERAL, so với nguong_canh_bao
--   Tồn khả dụng = lô còn hạn − số lượng trong đơn CHO_XUAT (BR03, V3).
SELECT t.ma_thuoc,
       t.ten_thuoc,
       k.ton_kha_dung,
       t.nguong_canh_bao,
       CASE
           WHEN k.ton_kha_dung <= 0                 THEN 'HET_HANG'
           WHEN k.ton_kha_dung <= t.nguong_canh_bao THEN 'SAP_HET'
           ELSE 'DU'
       END AS canh_bao
FROM thuoc t
CROSS JOIN LATERAL (SELECT fn_ton_kha_dung(t.thuoc_id) AS ton_kha_dung) k
WHERE t.is_active
ORDER BY (k.ton_kha_dung - t.nguong_canh_bao), t.ten_thuoc;

-- Q11. Những ca khám nào có tiền thuốc cao hơn mức trung bình của chính bác sĩ khám ca đó?
-- Người viết: TV3 – Lương Tiến Dũng | Kỹ thuật: Truy vấn con tương quan (AVG của cùng bac_si_id)
--   Bỏ ca khám DA_HUY và đơn DA_HUY. Ca khám không kê thuốc tính tiền thuốc = 0
--   (vẫn là một ca của bác sĩ đó nên được tính vào mức trung bình).
WITH tien_thuoc_ca AS (
    SELECT ck.ca_kham_id, ck.ma_ca_kham, ck.bac_si_id,
           COALESCE(SUM(ct.so_luong * ct.don_gia), 0) AS tien_thuoc
    FROM ca_kham ck
    LEFT JOIN don_thuoc d ON d.ca_kham_id = ck.ca_kham_id AND d.trang_thai <> 'DA_HUY'
    LEFT JOIN chi_tiet_don_thuoc ct ON ct.don_thuoc_id = d.don_thuoc_id
    WHERE ck.trang_thai <> 'DA_HUY'
    GROUP BY ck.ca_kham_id, ck.ma_ca_kham, ck.bac_si_id
)
SELECT a.ma_ca_kham,
       nv.ho_ten AS bac_si,
       a.tien_thuoc,
       ROUND((SELECT AVG(b.tien_thuoc)
              FROM tien_thuoc_ca b
              WHERE b.bac_si_id = a.bac_si_id), 2) AS trung_binh_cua_bac_si
FROM tien_thuoc_ca a
JOIN nhan_vien nv ON nv.nhan_vien_id = a.bac_si_id
WHERE a.tien_thuoc > (SELECT AVG(b.tien_thuoc)
                      FROM tien_thuoc_ca b
                      WHERE b.bac_si_id = a.bac_si_id)
ORDER BY nv.ho_ten, a.tien_thuoc DESC;

-- Q12. Tuần này những đơn thuốc nào bị sửa số lượng thuốc, ai sửa, từ bao nhiêu thành bao nhiêu?
-- Người viết: TV3 – Lương Tiến Dũng | Kỹ thuật: JSONB (data_changes->'changed'->'so_luong'->>'old'/'new')
--   Đọc audit_log do trigger BR06 (V4) ghi; "tuần này" tính từ 0 giờ thứ Hai.
SELECT d.ma_don_thuoc,
       th.ten_thuoc,
       a.thoi_diem,
       COALESCE(nv.ho_ten || ' (' || tk.ten_dang_nhap || ')', 'Không xác định') AS nguoi_sua,
       (a.data_changes -> 'changed' -> 'so_luong' ->> 'old')::INT AS so_luong_cu,
       (a.data_changes -> 'changed' -> 'so_luong' ->> 'new')::INT AS so_luong_moi
FROM audit_log a
JOIN don_thuoc d ON d.don_thuoc_id = (a.data_changes -> 'old' ->> 'don_thuoc_id')::BIGINT
JOIN thuoc th    ON th.thuoc_id    = (a.data_changes -> 'old' ->> 'thuoc_id')::BIGINT
LEFT JOIN tai_khoan tk ON tk.tai_khoan_id = a.nguoi_thuc_hien
LEFT JOIN nhan_vien nv ON nv.nhan_vien_id = tk.nhan_vien_id
WHERE a.ten_bang  = 'chi_tiet_don_thuoc'
  AND a.hanh_dong = 'UPDATE'
  AND a.data_changes -> 'changed' -> 'so_luong' IS NOT NULL
  AND a.thoi_diem >= date_trunc('week', NOW())
ORDER BY a.thoi_diem DESC;

-- =====================================================================
-- PHẦN TV4 (Q13 – Q16) – Phùng Thị Minh Ánh
-- =====================================================================
-- Q13. Thuốc nào có tổng tồn các lô còn hạn dưới ngưỡng cảnh báo (nguong_canh_bao)?
-- Người viết: TV4 – Phùng Thị Minh Ánh | Kỹ thuật: GROUP BY + HAVING
SELECT
    t.thuoc_id,
    t.ten_thuoc,
    t.nguong_canh_bao,
    COALESCE(SUM(lt.so_luong_ton), 0) AS tong_ton_con_han
FROM thuoc t
LEFT JOIN lo_thuoc lt
    ON lt.thuoc_id = t.thuoc_id
   AND lt.han_su_dung >= CURRENT_DATE
   AND lt.so_luong_ton > 0
GROUP BY t.thuoc_id, t.ten_thuoc, t.nguong_canh_bao
HAVING COALESCE(SUM(lt.so_luong_ton), 0) < t.nguong_canh_bao;

-- Q14. Những lô thuốc nào sắp hết hạn trong 30 ngày tới (kèm thuốc và nhà cung cấp, sắp theo FEFO)?
-- Người viết: TV4 – Phùng Thị Minh Ánh | Kỹ thuật: JOIN ≥ 3 bảng (lo_thuoc, thuoc, chi_tiet_phieu_nhap, phieu_nhap_kho, nha_cung_cap)
SELECT
    lt.lo_thuoc_id,
    lt.han_su_dung,
    lt.so_luong_ton,
    t.thuoc_id,
    t.ten_thuoc,
    ncc.nha_cung_cap_id,
    ncc.ten_ncc
FROM lo_thuoc lt
JOIN thuoc t
    ON t.thuoc_id = lt.thuoc_id
JOIN chi_tiet_phieu_nhap ctpn
    ON ctpn.lo_thuoc_id = lt.lo_thuoc_id
JOIN phieu_nhap_kho pn
    ON pn.phieu_nhap_id = ctpn.phieu_nhap_id
JOIN nha_cung_cap ncc
    ON ncc.nha_cung_cap_id = pn.nha_cung_cap_id
WHERE lt.han_su_dung >= CURRENT_DATE
  AND lt.han_su_dung <= CURRENT_DATE + INTERVAL '30 days'
  AND lt.so_luong_ton > 0
ORDER BY lt.han_su_dung ASC, lt.lo_thuoc_id ASC;

-- Q15. Nhà cung cấp nào đã cung cấp tất cả các loại thuốc thuộc danh mục BHYT?
-- Người viết: TV4 – Phùng Thị Minh Ánh | Kỹ thuật: Phép chia (NOT EXISTS lồng nhau)
SELECT
    ncc.nha_cung_cap_id,
    ncc.ten_ncc
FROM nha_cung_cap ncc
WHERE NOT EXISTS (
    SELECT 1
    FROM thuoc t_bhyt
    WHERE t_bhyt.thuoc_bhyt = TRUE
      AND NOT EXISTS (
          SELECT 1
          FROM phieu_nhap_kho pn
          JOIN chi_tiet_phieu_nhap ctpn
            ON ctpn.phieu_nhap_id = pn.phieu_nhap_id
          JOIN lo_thuoc lt
            ON lt.lo_thuoc_id = ctpn.lo_thuoc_id
          WHERE pn.nha_cung_cap_id = ncc.nha_cung_cap_id
            AND lt.thuoc_id = t_bhyt.thuoc_id
      )
);

-- Q16. Số lượng nhập kho lũy kế theo tháng của từng loại thuốc là bao nhiêu?
-- Người viết: TV4 – Phùng Thị Minh Ánh | Kỹ thuật: Window function (SUM OVER) + CTE
WITH nhap_theo_thang AS (
    SELECT
        lt.thuoc_id,
        date_trunc('month', pn.ngay_nhap)::date AS thang_nhap,
        SUM(ctpn.so_luong_nhap) AS so_luong_nhap_thang
    FROM chi_tiet_phieu_nhap ctpn
    JOIN phieu_nhap_kho pn
      ON pn.phieu_nhap_id = ctpn.phieu_nhap_id
    JOIN lo_thuoc lt
      ON lt.lo_thuoc_id = ctpn.lo_thuoc_id
    GROUP BY lt.thuoc_id, date_trunc('month', pn.ngay_nhap)::date
)
SELECT
    t.thuoc_id,
    t.ten_thuoc,
    ntt.thang_nhap,
    ntt.so_luong_nhap_thang,
    SUM(ntt.so_luong_nhap_thang) OVER (
        PARTITION BY ntt.thuoc_id
        ORDER BY ntt.thang_nhap ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS so_luong_nhap_luy_ke
FROM nhap_theo_thang ntt
JOIN thuoc t
  ON t.thuoc_id = ntt.thuoc_id
ORDER BY t.thuoc_id ASC, ntt.thang_nhap ASC;


-- =====================================================================
-- PHẦN TV5 (Q17 – Q20) – Đinh Tuấn Cường
-- =====================================================================

-- Q17. Liệt kê các bác sĩ có lịch trực trong tuần hiện tại nhưng không có lịch hẹn nào (không tính lịch hẹn đã hủy).
-- Người viết: TV5 – Đinh Tuấn Cường | Kỹ thuật: OUTER JOIN (LEFT JOIN)
SELECT
    nv.nhan_vien_id,
    nv.ma_nhan_vien,
    nv.ho_ten,
    kp.ten_khoa,
    COUNT(DISTINCT lt.lich_truc_id) AS so_ca_truc_trong_tuan
FROM lich_truc lt
JOIN nhan_vien nv ON nv.nhan_vien_id = lt.nhan_vien_id
JOIN khoa_phong kp ON kp.khoa_phong_id = nv.khoa_phong_id
JOIN tai_khoan tk ON tk.nhan_vien_id = nv.nhan_vien_id
JOIN vai_tro vt ON vt.vai_tro_id = tk.vai_tro_id
LEFT JOIN lich_hen lh
       ON lh.bac_si_id = nv.nhan_vien_id
      AND lh.ngay_kham >= date_trunc('week', CURRENT_DATE)::DATE
      AND lh.ngay_kham < (date_trunc('week', CURRENT_DATE) + INTERVAL '7 days')::DATE
      AND lh.trang_thai <> 'DA_HUY'
WHERE vt.ma_vai_tro = 'BAC_SI'
  AND lt.ngay_truc >= date_trunc('week', CURRENT_DATE)::DATE
  AND lt.ngay_truc < (date_trunc('week', CURRENT_DATE) + INTERVAL '7 days')::DATE
  AND lh.lich_hen_id IS NULL
GROUP BY nv.nhan_vien_id, nv.ma_nhan_vien, nv.ho_ten, kp.ten_khoa
ORDER BY nv.ma_nhan_vien;

-- Q18. Thống kê doanh thu các hóa đơn đã thanh toán theo từng tháng và từng khoa, kèm dòng tổng theo tháng và tổng toàn bệnh viện.
-- Người viết: TV5 – Đinh Tuấn Cường | Kỹ thuật: GROUP BY ROLLUP
SELECT
    CASE
        WHEN GROUPING(TO_CHAR(COALESCE(hd.ngay_thanh_toan, hd.ngay_lap), 'YYYY-MM')) = 1 THEN 'TỔNG CỘNG'
        ELSE TO_CHAR(COALESCE(hd.ngay_thanh_toan, hd.ngay_lap), 'YYYY-MM')
    END AS thang,
    CASE
        WHEN GROUPING(TO_CHAR(COALESCE(hd.ngay_thanh_toan, hd.ngay_lap), 'YYYY-MM')) = 1 THEN 'Tất cả khoa'
        WHEN GROUPING(kp.ten_khoa) = 1 THEN 'Tổng trong tháng'
        ELSE kp.ten_khoa
    END AS ten_khoa,
    COUNT(hd.hoa_don_id) AS so_hoa_don,
    SUM(hd.tong_tien) AS tong_doanh_thu
FROM hoa_don hd
JOIN ca_kham ck ON ck.ca_kham_id = hd.ca_kham_id
JOIN khoa_phong kp ON kp.khoa_phong_id = ck.khoa_phong_id
WHERE hd.trang_thai = 'DA_THANH_TOAN'
GROUP BY ROLLUP (
    TO_CHAR(COALESCE(hd.ngay_thanh_toan, hd.ngay_lap), 'YYYY-MM'),
    kp.ten_khoa
)
ORDER BY
    GROUPING(TO_CHAR(COALESCE(hd.ngay_thanh_toan, hd.ngay_lap), 'YYYY-MM')),
    TO_CHAR(COALESCE(hd.ngay_thanh_toan, hd.ngay_lap), 'YYYY-MM'),
    GROUPING(kp.ten_khoa),
    kp.ten_khoa;

-- Q19. So sánh doanh thu hóa đơn đã thanh toán của mỗi tháng với tháng liền trước (chênh lệch và tỷ lệ tăng trưởng %).
-- Người viết: TV5 – Đinh Tuấn Cường | Kỹ thuật: CTE (WITH) + Window Function (LAG)
WITH doanh_thu_thang AS (
    SELECT
        TO_CHAR(COALESCE(hd.ngay_thanh_toan, hd.ngay_lap), 'YYYY-MM') AS thang,
        COUNT(hd.hoa_don_id) AS so_hoa_don,
        SUM(hd.tong_tien) AS doanh_thu
    FROM hoa_don hd
    WHERE hd.trang_thai = 'DA_THANH_TOAN'
    GROUP BY TO_CHAR(COALESCE(hd.ngay_thanh_toan, hd.ngay_lap), 'YYYY-MM')
)
SELECT
    thang,
    so_hoa_don,
    doanh_thu,
    LAG(doanh_thu) OVER (ORDER BY thang) AS doanh_thu_thang_truoc,
    doanh_thu - LAG(doanh_thu) OVER (ORDER BY thang) AS chenh_lech,
    ROUND(
        100.0 * (doanh_thu - LAG(doanh_thu) OVER (ORDER BY thang))
        / NULLIF(LAG(doanh_thu) OVER (ORDER BY thang), 0),
        2
    ) AS ty_le_tang_truong_pct
FROM doanh_thu_thang
ORDER BY thang;

-- Q20. Tính tỷ lệ lịch hẹn bị hủy theo từng bác sĩ để đánh giá mức độ hủy lịch và phân bổ nguồn lực.
-- Người viết: TV5 – Đinh Tuấn Cường | Kỹ thuật: GROUP BY + Aggregate FILTER
SELECT
    bs.nhan_vien_id,
    bs.ma_nhan_vien,
    bs.ho_ten AS ten_bac_si,
    kp.ten_khoa,
    COUNT(lh.lich_hen_id) AS tong_lich_hen,
    COUNT(lh.lich_hen_id) FILTER (WHERE lh.trang_thai = 'DA_HUY') AS so_lich_huy,
    ROUND(
        100.0 * COUNT(lh.lich_hen_id) FILTER (WHERE lh.trang_thai = 'DA_HUY')
        / NULLIF(COUNT(lh.lich_hen_id), 0),
        2
    ) AS ty_le_huy_pct
FROM lich_hen lh
JOIN nhan_vien bs ON bs.nhan_vien_id = lh.bac_si_id
JOIN khoa_phong kp ON kp.khoa_phong_id = bs.khoa_phong_id
GROUP BY bs.nhan_vien_id, bs.ma_nhan_vien, bs.ho_ten, kp.ten_khoa
ORDER BY ty_le_huy_pct DESC, tong_lich_hen DESC;
