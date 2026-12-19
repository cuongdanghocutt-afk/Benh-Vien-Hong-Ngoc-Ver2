-- tests/sql/thu_br02_br04_br09_br11_br12.sql  (Tuần 3 - TV3, Issue #33)
-- Chạy SAU khi đã chạy V1, V2, V3, V3_1, V4, V6. Toàn bộ nằm trong 1 giao dịch và ROLLBACK ở cuối
-- => không để lại dữ liệu. Kết quả hiện ở bảng cuối cùng (cột dat = true là ĐẠT).
-- DBeaver: mở file, bấm Alt+X (Execute script), xem tab kết quả cuối cùng.
BEGIN;

CREATE TEMP TABLE kq (stt INT, mo_ta TEXT, dat BOOLEAN) ON COMMIT DROP;
CREATE TEMP TABLE ids (k TEXT PRIMARY KEY, v BIGINT) ON COMMIT DROP;

-- Lấy id đã lưu theo khóa
CREATE FUNCTION pg_temp.i(p_k TEXT) RETURNS BIGINT LANGUAGE sql AS $$ SELECT v FROM ids WHERE k = p_k $$;

-- Lấy don_thuoc_id theo mã (CALL không cho dùng subquery trong tham số)
CREATE FUNCTION pg_temp.idd(p_ma TEXT) RETURNS BIGINT LANGUAGE sql AS $$ SELECT don_thuoc_id FROM don_thuoc WHERE ma_don_thuoc = p_ma $$;

-- Đặt "người đang đăng nhập" (giống backend set app.current_user_id = tai_khoan_id)
CREATE FUNCTION pg_temp.dang_nhap(p_k TEXT) RETURNS VOID LANGUAGE sql AS $$
    SELECT set_config('app.current_user_id', COALESCE(pg_temp.i(p_k)::TEXT, ''), true) $$;

-- Câu lệnh PHẢI bị chặn, thông báo phải khớp mẫu; mọi tác động của câu lệnh bị hoàn tác
CREATE FUNCTION pg_temp.thu_chan(p_stt INT, p_mo_ta TEXT, p_sql TEXT, p_mau TEXT) RETURNS VOID
LANGUAGE plpgsql AS $$
BEGIN
    BEGIN
        EXECUTE p_sql;
        RAISE EXCEPTION 'KHONG_BI_CHAN';
    EXCEPTION WHEN OTHERS THEN
        INSERT INTO kq VALUES (p_stt, p_mo_ta || '  [lỗi: ' || left(SQLERRM, 70) || ']', SQLERRM LIKE p_mau);
    END;
END $$;

-- Câu lệnh HỢP LỆ, phải chạy không lỗi (tác động được giữ lại)
CREATE FUNCTION pg_temp.thu_duoc(p_stt INT, p_mo_ta TEXT, p_sql TEXT) RETURNS VOID
LANGUAGE plpgsql AS $$
BEGIN
    BEGIN
        EXECUTE p_sql;
        INSERT INTO kq VALUES (p_stt, p_mo_ta, TRUE);
    EXCEPTION WHEN OTHERS THEN
        INSERT INTO kq VALUES (p_stt, p_mo_ta || '  [lỗi: ' || left(SQLERRM, 80) || ']', FALSE);
    END;
END $$;

-- ===================== DỮ LIỆU NỀN =====================
INSERT INTO khoa_phong (ma_khoa, ten_khoa, loai_khoa) VALUES ('T6_KP', 'T6 khoa test', 'KHOA_LAM_SANG');
INSERT INTO vai_tro (ma_vai_tro, ten_vai_tro, db_role_name) VALUES ('BAC_SI', 'Bác sĩ', 'role_doctor')
    ON CONFLICT (ma_vai_tro) DO NOTHING;
INSERT INTO vai_tro (ma_vai_tro, ten_vai_tro, db_role_name) VALUES ('DUOC_SI', 'Dược sĩ', 'role_pharmacist')
    ON CONFLICT (ma_vai_tro) DO NOTHING;

INSERT INTO nhan_vien (ma_nhan_vien, ho_ten, chuc_danh, khoa_phong_id)
SELECT x.ma, x.ten, x.cd, (SELECT khoa_phong_id FROM khoa_phong WHERE ma_khoa = 'T6_KP')
FROM (VALUES ('T6_BS1','T6 Bác sĩ 1','Bác sĩ'), ('T6_BS2','T6 Bác sĩ 2','Bác sĩ'), ('T6_DS1','T6 Dược sĩ','Dược sĩ')) x(ma, ten, cd);

INSERT INTO tai_khoan (nhan_vien_id, vai_tro_id, ten_dang_nhap, mat_khau_hash)
SELECT nv.nhan_vien_id, vt.vai_tro_id, lower(nv.ma_nhan_vien), 'x'
FROM nhan_vien nv JOIN vai_tro vt ON vt.ma_vai_tro = CASE WHEN nv.ma_nhan_vien = 'T6_DS1' THEN 'DUOC_SI' ELSE 'BAC_SI' END
WHERE nv.ma_nhan_vien LIKE 'T6\_%';

INSERT INTO ids SELECT 'bs1',  nhan_vien_id FROM nhan_vien WHERE ma_nhan_vien = 'T6_BS1';
INSERT INTO ids SELECT 'bs2',  nhan_vien_id FROM nhan_vien WHERE ma_nhan_vien = 'T6_BS2';
INSERT INTO ids SELECT 'ds1',  nhan_vien_id FROM nhan_vien WHERE ma_nhan_vien = 'T6_DS1';
INSERT INTO ids SELECT 'tk_bs1', tai_khoan_id FROM tai_khoan WHERE ten_dang_nhap = 't6_bs1';
INSERT INTO ids SELECT 'tk_bs2', tai_khoan_id FROM tai_khoan WHERE ten_dang_nhap = 't6_bs2';
INSERT INTO ids SELECT 'tk_ds1', tai_khoan_id FROM tai_khoan WHERE ten_dang_nhap = 't6_ds1';

INSERT INTO benh_nhan (ma_benh_nhan, ho_ten, ngay_sinh, gioi_tinh) VALUES ('T6_BN1', 'T6 Bệnh nhân', '1990-01-01', 'NAM');

-- ca1,ca3,ca5: BS1 đang khám | ca2: BS2 đang khám | ca4: BS1 nhưng mới CHO_KHAM
INSERT INTO ca_kham (ma_ca_kham, benh_nhan_id, bac_si_id, khoa_phong_id, trang_thai)
SELECT c.ma, (SELECT benh_nhan_id FROM benh_nhan WHERE ma_benh_nhan = 'T6_BN1'),
       pg_temp.i(c.bs), (SELECT khoa_phong_id FROM khoa_phong WHERE ma_khoa = 'T6_KP'), c.tt
FROM (VALUES ('T6_CA1','bs1','DANG_KHAM'), ('T6_CA2','bs2','DANG_KHAM'), ('T6_CA3','bs1','DANG_KHAM'),
             ('T6_CA4','bs1','CHO_KHAM'),  ('T6_CA5','bs1','DANG_KHAM')) c(ma, bs, tt);
INSERT INTO ids SELECT lower(ma_ca_kham), ca_kham_id FROM ca_kham WHERE ma_ca_kham LIKE 'T6\_%';

INSERT INTO dich_vu_cls (ma_dich_vu, ten_dich_vu, loai_dich_vu, don_gia)
SELECT 'T6_DV' || n, 'T6 dịch vụ ' || n, 'XET_NGHIEM', 50000 FROM generate_series(1, 3) n;

INSERT INTO thuoc (ma_thuoc, ten_thuoc, don_vi_tinh, gia_ban) VALUES
    ('T6_T1', 'T6 thuốc 1', 'viên', 1000), ('T6_T2', 'T6 thuốc 2', 'viên', 2000), ('T6_T3', 'T6 thuốc hết hàng', 'viên', 3000);
INSERT INTO ids SELECT lower(ma_thuoc), thuoc_id FROM thuoc WHERE ma_thuoc LIKE 'T6\_%';

-- Thuốc 1: lô A (hạn +10 ngày, tồn 5), lô B (hạn +100 ngày, tồn 20), lô X (ĐÃ HẾT HẠN, tồn 100)
-- Thuốc 2: lô C (hạn +30 ngày, tồn 3). Thuốc 3: chỉ có lô hết hạn => không khả dụng
INSERT INTO lo_thuoc (thuoc_id, so_lo, ngay_san_xuat, han_su_dung, so_luong_ton)
SELECT pg_temp.i(l.t), l.so_lo, CURRENT_DATE - 400, CURRENT_DATE + l.hsd, l.ton
FROM (VALUES ('t6_t1','T6_A',10,5), ('t6_t1','T6_B',100,20), ('t6_t1','T6_X',-1,100),
             ('t6_t2','T6_C',30,3), ('t6_t3','T6_Y',-5,50)) l(t, so_lo, hsd, ton);
INSERT INTO ids SELECT lower(so_lo), lo_thuoc_id FROM lo_thuoc WHERE so_lo LIKE 'T6\_%';

-- ===================== BR02 =====================
SELECT pg_temp.dang_nhap('tk_bs1');
SELECT pg_temp.thu_duoc(1, 'BR02 hợp lệ: kê đơn cho ca DANG_KHAM',
  format($q$INSERT INTO don_thuoc (ma_don_thuoc, ca_kham_id, bac_si_id) VALUES ('T6_DT1', %s, %s)$q$, pg_temp.i('t6_ca1'), pg_temp.i('bs1')));
SELECT pg_temp.thu_chan(2, 'BR02 vi phạm: kê đơn cho ca CHO_KHAM',
  format($q$INSERT INTO don_thuoc (ma_don_thuoc, ca_kham_id, bac_si_id) VALUES ('T6_DTX', %s, %s)$q$, pg_temp.i('t6_ca4'), pg_temp.i('bs1')), 'BR02:%');
SELECT pg_temp.thu_duoc(3, 'BR02 hợp lệ: chỉ định CLS cho ca DANG_KHAM',
  format('INSERT INTO chi_tiet_chi_dinh (ca_kham_id, dich_vu_cls_id, don_gia) SELECT %s, dich_vu_cls_id, 50000 FROM dich_vu_cls WHERE ma_dich_vu = %L', pg_temp.i('t6_ca1'), 'T6_DV1'));
SELECT pg_temp.thu_chan(4, 'BR02 vi phạm: chỉ định CLS cho ca CHO_KHAM',
  format('INSERT INTO chi_tiet_chi_dinh (ca_kham_id, dich_vu_cls_id, don_gia) SELECT %s, dich_vu_cls_id, 50000 FROM dich_vu_cls WHERE ma_dich_vu = %L', pg_temp.i('t6_ca4'), 'T6_DV1'), 'BR02:%');

-- ===================== BR09 =====================
-- Chuẩn bị (không đăng nhập => bỏ qua BR12): DV2 đang thực hiện, DV3 chờ thực hiện
SELECT pg_temp.dang_nhap('none');
INSERT INTO chi_tiet_chi_dinh (ca_kham_id, dich_vu_cls_id, don_gia, trang_thai)
SELECT pg_temp.i('t6_ca1'), dich_vu_cls_id, 50000, CASE ma_dich_vu WHEN 'T6_DV2' THEN 'DANG_THUC_HIEN' ELSE 'CHO_THUC_HIEN' END
FROM dich_vu_cls WHERE ma_dich_vu IN ('T6_DV2', 'T6_DV3');

SELECT pg_temp.thu_chan(5, 'BR09 vi phạm: hủy chỉ định đang DANG_THUC_HIEN',
  $q$UPDATE chi_tiet_chi_dinh SET trang_thai = 'DA_HUY', ly_do_huy = 'test'
     WHERE dich_vu_cls_id = (SELECT dich_vu_cls_id FROM dich_vu_cls WHERE ma_dich_vu = 'T6_DV2')$q$, 'BR09:%');
SELECT pg_temp.thu_chan(6, 'BR09 vi phạm: xóa chỉ định đang DANG_THUC_HIEN',
  $q$DELETE FROM chi_tiet_chi_dinh WHERE dich_vu_cls_id = (SELECT dich_vu_cls_id FROM dich_vu_cls WHERE ma_dich_vu = 'T6_DV2')$q$, 'BR09:%');
SELECT pg_temp.thu_duoc(7, 'BR09 hợp lệ: hủy chỉ định CHO_THUC_HIEN',
  $q$UPDATE chi_tiet_chi_dinh SET trang_thai = 'DA_HUY', ly_do_huy = 'test'
     WHERE dich_vu_cls_id = (SELECT dich_vu_cls_id FROM dich_vu_cls WHERE ma_dich_vu = 'T6_DV3')$q$);
SELECT pg_temp.thu_duoc(8, 'BR09 hợp lệ: xóa chỉ định CHO_THUC_HIEN',
  $q$DELETE FROM chi_tiet_chi_dinh WHERE dich_vu_cls_id = (SELECT dich_vu_cls_id FROM dich_vu_cls WHERE ma_dich_vu = 'T6_DV1')$q$);

-- ===================== BR12 =====================
SELECT pg_temp.dang_nhap('tk_bs1');
SELECT pg_temp.thu_duoc(9, 'BR12 hợp lệ: BS1 sửa chẩn đoán ca của mình',
  format($q$UPDATE ca_kham SET chan_doan = 'ok' WHERE ca_kham_id = %s$q$, pg_temp.i('t6_ca1')));
SELECT pg_temp.thu_chan(10, 'BR12 vi phạm: BS1 sửa ca khám của BS2',
  format($q$UPDATE ca_kham SET chan_doan = 'hack' WHERE ca_kham_id = %s$q$, pg_temp.i('t6_ca2')), 'BR12:%');
SELECT pg_temp.thu_chan(11, 'BR12 vi phạm: BS1 chỉ định CLS vào ca của BS2',
  format('INSERT INTO chi_tiet_chi_dinh (ca_kham_id, dich_vu_cls_id, don_gia) SELECT %s, dich_vu_cls_id, 1 FROM dich_vu_cls WHERE ma_dich_vu = %L', pg_temp.i('t6_ca2'), 'T6_DV1'), 'BR12:%');
SELECT pg_temp.thu_chan(12, 'BR12 vi phạm: BS1 kê đơn vào ca của BS2',
  format($q$INSERT INTO don_thuoc (ma_don_thuoc, ca_kham_id, bac_si_id) VALUES ('T6_DTY', %s, %s)$q$, pg_temp.i('t6_ca2'), pg_temp.i('bs2')), 'BR12:%');
-- Đơn của BS2 (tạo khi đăng nhập BS2), rồi BS1 thử thêm dòng thuốc / xóa
SELECT pg_temp.dang_nhap('tk_bs2');
INSERT INTO don_thuoc (ma_don_thuoc, ca_kham_id, bac_si_id) VALUES ('T6_DT_BS2', pg_temp.i('t6_ca2'), pg_temp.i('bs2'));
SELECT pg_temp.dang_nhap('tk_bs1');
SELECT pg_temp.thu_chan(13, 'BR12 vi phạm: BS1 thêm dòng thuốc vào đơn của BS2',
  format($q$INSERT INTO chi_tiet_don_thuoc (don_thuoc_id, thuoc_id, so_luong, don_gia, lieu_dung, so_ngay_dung, cach_dung)
            SELECT don_thuoc_id, %s, 1, 1000, '1v', 1, 'uống' FROM don_thuoc WHERE ma_don_thuoc = 'T6_DT_BS2'$q$, pg_temp.i('t6_t1')), 'BR12:%');
SELECT pg_temp.thu_chan(14, 'BR12 vi phạm: BS1 xóa đơn thuốc của BS2',
  $q$DELETE FROM don_thuoc WHERE ma_don_thuoc = 'T6_DT_BS2'$q$, 'BR12:%');
SELECT pg_temp.dang_nhap('none');
SELECT pg_temp.thu_duoc(15, 'BR12 bỏ qua khi không có người dùng đăng nhập (seed/admin)',
  format($q$UPDATE ca_kham SET chan_doan = 'admin sửa' WHERE ca_kham_id = %s$q$, pg_temp.i('t6_ca2')));

-- ===================== BR04 / BR11: xuất kho FEFO =====================
-- Đơn 2 dòng cần xuất: thuốc 1 x12 (cần 2 lô), ca1 -> T6_DT1 ; đơn 2 (thuốc 2 x3) ở ca3
SELECT pg_temp.dang_nhap('tk_bs1');
INSERT INTO chi_tiet_don_thuoc (don_thuoc_id, thuoc_id, so_luong, don_gia, lieu_dung, so_ngay_dung, cach_dung)
SELECT d.don_thuoc_id, pg_temp.i('t6_t1'), 12, 1000, '2v/ngày', 6, 'uống' FROM don_thuoc d WHERE ma_don_thuoc = 'T6_DT1';
INSERT INTO don_thuoc (ma_don_thuoc, ca_kham_id, bac_si_id) VALUES ('T6_DT2', pg_temp.i('t6_ca3'), pg_temp.i('bs1'));
INSERT INTO chi_tiet_don_thuoc (don_thuoc_id, thuoc_id, so_luong, don_gia, lieu_dung, so_ngay_dung, cach_dung)
SELECT d.don_thuoc_id, pg_temp.i('t6_t2'), 3, 2000, '1v/ngày', 3, 'uống' FROM don_thuoc d WHERE ma_don_thuoc = 'T6_DT2';

-- View thuốc khả dụng
INSERT INTO kq SELECT 16, 'View: thuốc 1 (còn lô hạn) có trong v_thuoc_kha_dung, ton_kha_dung = 25 - 12 (đơn giữ chỗ) = 13',
       EXISTS (SELECT 1 FROM v_thuoc_kha_dung WHERE ma_thuoc = 'T6_T1' AND ton_kha_dung = 13);
INSERT INTO kq SELECT 17, 'View: thuốc 3 (chỉ có lô hết hạn) KHÔNG có trong v_thuoc_kha_dung',
       NOT EXISTS (SELECT 1 FROM v_thuoc_kha_dung WHERE ma_thuoc = 'T6_T3');

-- BR04: chèn tay dòng xuất vào lô hết hạn phải bị chặn
SELECT pg_temp.thu_chan(18, 'BR04 vi phạm: xuất từ lô đã hết hạn',
  format($q$INSERT INTO chi_tiet_xuat_lo (chi_tiet_dt_id, lo_thuoc_id, so_luong_xuat)
            SELECT chi_tiet_dt_id, %s, 1 FROM chi_tiet_don_thuoc WHERE thuoc_id = %s$q$, pg_temp.i('t6_x'), pg_temp.i('t6_t1')), 'BR04:%');
SELECT pg_temp.thu_chan(19, 'BR04 vi phạm: xuất vượt tồn lô A (5) -> 6',
  format($q$INSERT INTO chi_tiet_xuat_lo (chi_tiet_dt_id, lo_thuoc_id, so_luong_xuat)
            SELECT chi_tiet_dt_id, %s, 6 FROM chi_tiet_don_thuoc WHERE thuoc_id = %s$q$, pg_temp.i('t6_a'), pg_temp.i('t6_t1')), 'BR04:%');
SELECT pg_temp.thu_chan(20, 'BR11 vi phạm: dòng đơn thuốc 1 nhưng chọn lô của thuốc 2',
  format($q$INSERT INTO chi_tiet_xuat_lo (chi_tiet_dt_id, lo_thuoc_id, so_luong_xuat)
            SELECT chi_tiet_dt_id, %s, 1 FROM chi_tiet_don_thuoc WHERE thuoc_id = %s$q$, pg_temp.i('t6_c'), pg_temp.i('t6_t1')), 'BR11:%');

-- BR11 thiếu hàng: hạ tồn lô C xuống 1 rồi xuất đơn 2 (cần 3) => phải lỗi và KHÔNG đổi gì
SELECT pg_temp.dang_nhap('none');
UPDATE lo_thuoc SET so_luong_ton = 1 WHERE lo_thuoc_id = pg_temp.i('t6_c');
SELECT pg_temp.dang_nhap('tk_ds1');
SELECT pg_temp.thu_chan(21, 'BR11 vi phạm: xuất đơn khi thiếu tồn lô còn hạn',
  format('CALL sp_xuat_kho_fefo(%s, %s)', pg_temp.idd('T6_DT2'), pg_temp.i('ds1')), 'BR11:%');
INSERT INTO kq SELECT 22, 'Sau lỗi: đơn 2 vẫn CHO_XUAT, lô C vẫn tồn 1, chưa có dòng xuất',
       (SELECT trang_thai FROM don_thuoc WHERE ma_don_thuoc = 'T6_DT2') = 'CHO_XUAT'
       AND (SELECT so_luong_ton FROM lo_thuoc WHERE lo_thuoc_id = pg_temp.i('t6_c')) = 1
       AND NOT EXISTS (SELECT 1 FROM chi_tiet_xuat_lo WHERE lo_thuoc_id = pg_temp.i('t6_c'));

-- BR11 hợp lệ: xuất đơn 1 (12 viên): lô A (5, hạn sớm) hết trước, lô B còn 20 - 7 = 13, lô X hết hạn không đụng
SELECT pg_temp.thu_duoc(23, 'BR11 hợp lệ: dược sĩ xuất đơn 1 (cần 2 lô) không lỗi',
  format('CALL sp_xuat_kho_fefo(%s, %s)', pg_temp.idd('T6_DT1'), pg_temp.i('ds1')));
INSERT INTO kq SELECT 24, 'FEFO: lô A (hạn sớm nhất) xuất hết -> tồn 0',
       (SELECT so_luong_ton FROM lo_thuoc WHERE lo_thuoc_id = pg_temp.i('t6_a')) = 0;
INSERT INTO kq SELECT 25, 'FEFO: lô B bị trừ phần còn lại 7 -> tồn 13',
       (SELECT so_luong_ton FROM lo_thuoc WHERE lo_thuoc_id = pg_temp.i('t6_b')) = 13;
INSERT INTO kq SELECT 26, 'FEFO: lô hết hạn X không bị đụng (vẫn 100)',
       (SELECT so_luong_ton FROM lo_thuoc WHERE lo_thuoc_id = pg_temp.i('t6_x')) = 100;
INSERT INTO kq SELECT 27, 'Có đúng 2 dòng chi_tiet_xuat_lo (A=5, B=7)',
       (SELECT count(*) FROM chi_tiet_xuat_lo) = 2
       AND (SELECT so_luong_xuat FROM chi_tiet_xuat_lo WHERE lo_thuoc_id = pg_temp.i('t6_a')) = 5
       AND (SELECT so_luong_xuat FROM chi_tiet_xuat_lo WHERE lo_thuoc_id = pg_temp.i('t6_b')) = 7;
INSERT INTO kq SELECT 28, 'Đơn 1 chuyển DA_XUAT, ghi dược sĩ và thời gian xuất',
       (SELECT trang_thai = 'DA_XUAT' AND duoc_si_xuat_id = pg_temp.i('ds1') AND thoi_gian_xuat IS NOT NULL
        FROM don_thuoc WHERE ma_don_thuoc = 'T6_DT1');
SELECT pg_temp.thu_chan(29, 'BR11 vi phạm: xuất lại đơn đã DA_XUAT',
  format('CALL sp_xuat_kho_fefo(%s, %s)', pg_temp.idd('T6_DT1'), pg_temp.i('ds1')), 'BR11:%');
INSERT INTO kq SELECT 30, 'Không có lô nào bị tồn âm',
       NOT EXISTS (SELECT 1 FROM lo_thuoc WHERE so_luong_ton < 0);
-- BR12 không cản dược sĩ cập nhật đơn của bác sĩ
SELECT pg_temp.thu_duoc(31, 'BR12 không áp cho dược sĩ: dược sĩ sửa lời dặn đơn 2',
  $q$UPDATE don_thuoc SET loi_dan = 'dược sĩ ghi chú' WHERE ma_don_thuoc = 'T6_DT2'$q$);

-- ===================== KẾT QUẢ =====================
SELECT stt, CASE WHEN dat THEN 'ĐẠT' ELSE 'SAI' END AS ket_qua, mo_ta FROM kq ORDER BY stt;
SELECT count(*) FILTER (WHERE dat) AS so_dat, count(*) FILTER (WHERE NOT dat) AS so_sai, count(*) AS tong FROM kq;

ROLLBACK;
