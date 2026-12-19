-- V6__xuat_kho_va_nghiep_vu_bac_si.sql  (Tuần 3 - TV3, Issue #33)
-- Gồm: BR02, BR04, BR09, BR11 (xuất kho FEFO), BR12 + view v_thuoc_kha_dung
-- Phụ thuộc: V1..V4 (fn_ton_kha_dung ở V3). KHÔNG phụ thuộc V5 (của TV2).
-- Quy ước: các hàm trigger đọc bảng mà vai trò gọi có thể không có quyền => SECURITY DEFINER
-- kèm SET search_path cố định (giống V3/V4) để không bị đánh tráo bảng.

-- ---------------------------------------------------------------------------
-- 0. Hàm phụ: lấy nhân viên đang đăng nhập (ứng dụng set app.current_user_id = tai_khoan_id)
--    Trả NULL nếu chưa set (seed, migration, admin chạy tay) hoặc tài khoản không hợp lệ.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_bac_si_dang_nhap()
RETURNS BIGINT
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_text TEXT := current_setting('app.current_user_id', true); -- true: không lỗi nếu chưa set
    v_nv   BIGINT;
BEGIN
    IF v_text IS NULL OR v_text !~ '^[0-9]+$' THEN
        RETURN NULL;
    END IF;
    -- Chỉ trả về khi tài khoản đang hoạt động VÀ có vai trò BAC_SI
    SELECT tk.nhan_vien_id INTO v_nv
    FROM tai_khoan tk
    JOIN vai_tro vt ON vt.vai_tro_id = tk.vai_tro_id
    WHERE tk.tai_khoan_id = v_text::BIGINT
      AND tk.is_active
      AND vt.ma_vai_tro = 'BAC_SI';
    RETURN v_nv;
END;
$$;

-- ---------------------------------------------------------------------------
-- 1. BR02: chỉ được kê đơn / chỉ định CLS khi ca khám đang DANG_KHAM
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_br02_ca_kham_dang_kham()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_tt VARCHAR(20);
BEGIN
    SELECT trang_thai INTO v_tt FROM ca_kham WHERE ca_kham_id = NEW.ca_kham_id;
    IF v_tt IS DISTINCT FROM 'DANG_KHAM' THEN
        RAISE EXCEPTION 'BR02: Ca khám % đang ở trạng thái %, chỉ được kê đơn/chỉ định khi DANG_KHAM',
            NEW.ca_kham_id, COALESCE(v_tt, 'không tồn tại')
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_br02_don_thuoc ON don_thuoc;
CREATE TRIGGER trg_br02_don_thuoc
    BEFORE INSERT ON don_thuoc
    FOR EACH ROW EXECUTE FUNCTION fn_br02_ca_kham_dang_kham();

DROP TRIGGER IF EXISTS trg_br02_chi_dinh ON chi_tiet_chi_dinh;
CREATE TRIGGER trg_br02_chi_dinh
    BEFORE INSERT ON chi_tiet_chi_dinh
    FOR EACH ROW EXECUTE FUNCTION fn_br02_ca_kham_dang_kham();

-- ---------------------------------------------------------------------------
-- 2. BR09: chỉ hủy / xóa chỉ định CLS khi còn CHO_THUC_HIEN
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_br09_huy_chi_dinh()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.trang_thai <> 'CHO_THUC_HIEN' THEN
        IF TG_OP = 'DELETE' THEN
            RAISE EXCEPTION 'BR09: Không được xóa chỉ định đang ở trạng thái % (chỉ xóa khi CHO_THUC_HIEN)', OLD.trang_thai
                USING ERRCODE = 'check_violation';
        ELSIF NEW.trang_thai = 'DA_HUY' THEN
            RAISE EXCEPTION 'BR09: Không được hủy chỉ định đang ở trạng thái % (chỉ hủy khi CHO_THUC_HIEN)', OLD.trang_thai
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_br09_chi_dinh ON chi_tiet_chi_dinh;
CREATE TRIGGER trg_br09_chi_dinh
    BEFORE UPDATE OF trang_thai OR DELETE ON chi_tiet_chi_dinh
    FOR EACH ROW EXECUTE FUNCTION fn_br09_huy_chi_dinh();

-- ---------------------------------------------------------------------------
-- 3. BR12: bác sĩ chỉ được tạo/sửa/xóa dữ liệu của ca khám do CHÍNH MÌNH phụ trách
--    Chỉ áp dụng khi người đăng nhập có vai trò BAC_SI (dược sĩ vẫn cần cập nhật don_thuoc).
--    Chủ sở hữu = ca_kham.bac_si_id. Dùng to_jsonb để 1 hàm dùng chung cho 4 bảng.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_br12_chu_ca_kham()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_me    BIGINT := fn_bac_si_dang_nhap();
    v_row   JSONB;
    v_ca    BIGINT;
    v_chu   BIGINT;
BEGIN
    IF v_me IS NULL THEN
        RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END; -- không phải bác sĩ đăng nhập: bỏ qua
    END IF;

    -- Kiểm tra bản ghi CŨ (UPDATE/DELETE) rồi bản ghi MỚI (INSERT/UPDATE)
    FOR i IN 1..2 LOOP
        IF i = 1 THEN
            IF TG_OP = 'INSERT' THEN CONTINUE; END IF;
            v_row := to_jsonb(OLD);
        ELSE
            IF TG_OP = 'DELETE' THEN CONTINUE; END IF;
            v_row := to_jsonb(NEW);
        END IF;

        IF TG_TABLE_NAME = 'ca_kham' THEN
            v_chu := (v_row->>'bac_si_id')::BIGINT;
        ELSE
            IF TG_TABLE_NAME = 'chi_tiet_don_thuoc' THEN
                SELECT ca_kham_id INTO v_ca FROM don_thuoc
                WHERE don_thuoc_id = (v_row->>'don_thuoc_id')::BIGINT;
            ELSE -- don_thuoc, chi_tiet_chi_dinh có sẵn ca_kham_id
                v_ca := (v_row->>'ca_kham_id')::BIGINT;
            END IF;
            SELECT bac_si_id INTO v_chu FROM ca_kham WHERE ca_kham_id = v_ca;
        END IF;

        IF v_chu IS DISTINCT FROM v_me THEN
            RAISE EXCEPTION 'BR12: Bác sĩ % không được thao tác (%) trên dữ liệu của ca khám do bác sĩ % phụ trách',
                v_me, TG_OP, COALESCE(v_chu::TEXT, '?')
                USING ERRCODE = 'insufficient_privilege';
        END IF;
    END LOOP;

    RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END;
$$;

-- Tên trigger "trg_br12_*" xếp SAU "trg_br05_*" và TRƯỚC "trg_chan_ke_vuot_ton" (Postgres chạy theo thứ tự tên)
DROP TRIGGER IF EXISTS trg_br12_ca_kham ON ca_kham;
CREATE TRIGGER trg_br12_ca_kham
    BEFORE INSERT OR UPDATE OR DELETE ON ca_kham
    FOR EACH ROW EXECUTE FUNCTION fn_br12_chu_ca_kham();

DROP TRIGGER IF EXISTS trg_br12_don_thuoc ON don_thuoc;
CREATE TRIGGER trg_br12_don_thuoc
    BEFORE INSERT OR UPDATE OR DELETE ON don_thuoc
    FOR EACH ROW EXECUTE FUNCTION fn_br12_chu_ca_kham();

DROP TRIGGER IF EXISTS trg_br12_chi_dinh ON chi_tiet_chi_dinh;
CREATE TRIGGER trg_br12_chi_dinh
    BEFORE INSERT OR UPDATE OR DELETE ON chi_tiet_chi_dinh
    FOR EACH ROW EXECUTE FUNCTION fn_br12_chu_ca_kham();

DROP TRIGGER IF EXISTS trg_br12_chi_tiet_don_thuoc ON chi_tiet_don_thuoc;
CREATE TRIGGER trg_br12_chi_tiet_don_thuoc
    BEFORE INSERT OR UPDATE OR DELETE ON chi_tiet_don_thuoc
    FOR EACH ROW EXECUTE FUNCTION fn_br12_chu_ca_kham();

-- ---------------------------------------------------------------------------
-- 4. View thuốc khả dụng cho bác sĩ: không lộ giá nhập/lô, chỉ thuốc còn tồn khả dụng > 0
--    (dùng lại fn_ton_kha_dung nên cùng quy tắc "lô còn hạn: han_su_dung > hôm nay")
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_thuoc_kha_dung AS
SELECT t.thuoc_id, t.ma_thuoc, t.ten_thuoc, t.hoat_chat, t.don_vi_tinh, t.gia_ban,
       t.thuoc_bhyt, k.ton_kha_dung
FROM thuoc t
CROSS JOIN LATERAL (SELECT fn_ton_kha_dung(t.thuoc_id) AS ton_kha_dung) k
WHERE t.is_active
  AND k.ton_kha_dung > 0;

-- ---------------------------------------------------------------------------
-- 5. BR04 + BR11: trigger bảo vệ chi_tiet_xuat_lo (chốt chặn cuối, kể cả khi INSERT tay)
--    - Lô hết hạn không được xuất (BR04)
--    - Lô phải đúng thuốc của dòng đơn (BR11)
--    - Không xuất quá tồn lô (BR04). Thủ tục phải INSERT dòng xuất TRƯỚC rồi mới trừ tồn.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_br04_chi_tiet_xuat_lo()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_lo       lo_thuoc%ROWTYPE;
    v_thuoc_dt BIGINT;
BEGIN
    SELECT * INTO v_lo FROM lo_thuoc WHERE lo_thuoc_id = NEW.lo_thuoc_id;
    SELECT thuoc_id INTO v_thuoc_dt FROM chi_tiet_don_thuoc WHERE chi_tiet_dt_id = NEW.chi_tiet_dt_id;

    IF v_lo.han_su_dung <= CURRENT_DATE THEN
        RAISE EXCEPTION 'BR04: Lô % (thuốc %) đã hết hạn ngày %, không được xuất',
            v_lo.so_lo, v_lo.thuoc_id, v_lo.han_su_dung USING ERRCODE = 'check_violation';
    END IF;
    IF v_lo.thuoc_id IS DISTINCT FROM v_thuoc_dt THEN
        RAISE EXCEPTION 'BR11: Lô % thuộc thuốc % nhưng dòng đơn kê thuốc %',
            v_lo.so_lo, v_lo.thuoc_id, v_thuoc_dt USING ERRCODE = 'check_violation';
    END IF;
    IF TG_OP = 'INSERT' AND v_lo.so_luong_ton < NEW.so_luong_xuat THEN
        RAISE EXCEPTION 'BR04: Lô % chỉ còn % nhưng yêu cầu xuất %',
            v_lo.so_lo, v_lo.so_luong_ton, NEW.so_luong_xuat USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_br04_xuat_lo ON chi_tiet_xuat_lo;
CREATE TRIGGER trg_br04_xuat_lo
    BEFORE INSERT OR UPDATE OF lo_thuoc_id, so_luong_xuat ON chi_tiet_xuat_lo
    FOR EACH ROW EXECUTE FUNCTION fn_br04_chi_tiet_xuat_lo();

-- ---------------------------------------------------------------------------
-- 6. sp_xuat_kho_fefo: dược sĩ xuất kho cho 1 đơn, lấy lô HẾT HẠN SỚM NHẤT trước (FEFO)
--    Toàn bộ chạy trong 1 giao dịch của lời gọi CALL: lỗi ở đâu thì rollback hết, tồn không đổi.
--    Khóa: don_thuoc rồi các lô theo thứ tự (han_su_dung, lo_thuoc_id) => 2 dược sĩ xuất song song
--    không deadlock và không trừ trùng.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_xuat_kho_fefo(p_don_thuoc_id BIGINT, p_duoc_si_id BIGINT)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_tt     VARCHAR(20);
    v_dong   RECORD;
    v_lo     RECORD;
    v_can    INT;   -- số lượng còn cần xuất cho dòng hiện tại
    v_lay    INT;
    v_so_dong INT := 0;
BEGIN
    BEGIN
        SELECT trang_thai INTO v_tt FROM don_thuoc WHERE don_thuoc_id = p_don_thuoc_id FOR UPDATE;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Đơn thuốc % không tồn tại', p_don_thuoc_id;
        END IF;
        IF v_tt <> 'CHO_XUAT' THEN
            RAISE EXCEPTION 'BR11: Đơn thuốc % đang ở trạng thái %, chỉ xuất được đơn CHO_XUAT', p_don_thuoc_id, v_tt;
        END IF;
        IF NOT EXISTS (SELECT 1 FROM nhan_vien WHERE nhan_vien_id = p_duoc_si_id AND is_active) THEN
            RAISE EXCEPTION 'Dược sĩ % không tồn tại hoặc đã ngừng hoạt động', p_duoc_si_id;
        END IF;

        FOR v_dong IN
            SELECT chi_tiet_dt_id, thuoc_id, so_luong
            FROM chi_tiet_don_thuoc WHERE don_thuoc_id = p_don_thuoc_id
            ORDER BY thuoc_id
        LOOP
            v_so_dong := v_so_dong + 1;
            v_can := v_dong.so_luong;

            FOR v_lo IN
                SELECT lo_thuoc_id, so_luong_ton
                FROM lo_thuoc
                WHERE thuoc_id = v_dong.thuoc_id
                  AND han_su_dung > CURRENT_DATE
                  AND so_luong_ton > 0
                ORDER BY han_su_dung, lo_thuoc_id
                FOR UPDATE
            LOOP
                EXIT WHEN v_can <= 0;
                v_lay := LEAST(v_can, v_lo.so_luong_ton);
                -- Ghi dòng xuất TRƯỚC (trigger BR04 kiểm tra tồn lô lúc này), rồi mới trừ tồn
                INSERT INTO chi_tiet_xuat_lo (chi_tiet_dt_id, lo_thuoc_id, so_luong_xuat)
                VALUES (v_dong.chi_tiet_dt_id, v_lo.lo_thuoc_id, v_lay);
                UPDATE lo_thuoc SET so_luong_ton = so_luong_ton - v_lay WHERE lo_thuoc_id = v_lo.lo_thuoc_id;
                v_can := v_can - v_lay;
            END LOOP;

            IF v_can > 0 THEN
                RAISE EXCEPTION 'BR11: Thuốc % không đủ tồn ở các lô còn hạn, còn thiếu %', v_dong.thuoc_id, v_can;
            END IF;
        END LOOP;

        IF v_so_dong = 0 THEN
            RAISE EXCEPTION 'Đơn thuốc % không có dòng thuốc nào', p_don_thuoc_id;
        END IF;

        UPDATE don_thuoc
        SET trang_thai = 'DA_XUAT', duoc_si_xuat_id = p_duoc_si_id, thoi_gian_xuat = NOW()
        WHERE don_thuoc_id = p_don_thuoc_id;
    EXCEPTION WHEN OTHERS THEN
        -- Giữ nguyên thông báo nghiệp vụ BRxx, các lỗi khác gắn tên thủ tục để dễ truy vết
        IF SQLERRM ~ '^BR[0-9]{2}:' THEN
            RAISE;
        END IF;
        RAISE EXCEPTION 'sp_xuat_kho_fefo: %', SQLERRM;
    END;
END;
$$;

-- Chỉ dược sĩ (qua role_pharmacist) được gọi; việc GRANT làm ở R__phan_quyen.sql của TV4:
--   GRANT EXECUTE ON PROCEDURE sp_xuat_kho_fefo(BIGINT, BIGINT) TO role_pharmacist;
--   GRANT SELECT ON v_thuoc_kha_dung TO role_doctor;
REVOKE EXECUTE ON PROCEDURE sp_xuat_kho_fefo(BIGINT, BIGINT) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION fn_bac_si_dang_nhap() FROM PUBLIC;
