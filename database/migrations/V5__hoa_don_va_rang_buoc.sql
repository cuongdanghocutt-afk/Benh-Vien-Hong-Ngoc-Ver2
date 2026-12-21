
-- ============================================================================
-- V5__hoa_don_va_rang_buoc.sql
-- TV2 - Tuan 3 - DT01
-- BR07: Ham tinh vien phi + thu tuc lap hoa don
-- BR14: Bao ve hoa don da thanh toan
-- BR15: Ngay sinh benh nhan khong duoc o tuong lai
-- Phu thuoc V1-V4
-- ============================================================================

-- 1. Sequence sinh ma hoa don
CREATE SEQUENCE IF NOT EXISTS seq_hoa_don_ma
    AS BIGINT
    START WITH 1
    INCREMENT BY 1;


-- ============================================================================
-- 2. BR07 - HAM TINH VIEN PHI
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_tinh_vien_phi(p_ca_kham_id BIGINT)
RETURNS TABLE (
    tien_kham NUMERIC(12,2),
    tien_cls NUMERIC(12,2),
    tien_thuoc NUMERIC(12,2),
    bhyt_chi_tra NUMERIC(12,2)
)
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_benh_nhan_id BIGINT;
    v_ngay_kham DATE;
    v_muc_huong NUMERIC(5,2) := 0;
    v_cls_bhyt NUMERIC(12,2) := 0;
    v_thuoc_bhyt NUMERIC(12,2) := 0;
    v_tien_kham NUMERIC(12,2) := 0;
    v_tien_cls NUMERIC(12,2) := 0;
    v_tien_thuoc NUMERIC(12,2) := 0;
    v_tien_bhyt NUMERIC(12,2) := 0;
BEGIN
    -- Lay thong tin ca kham
    SELECT ck.benh_nhan_id,
           ck.thoi_gian_kham::DATE,
           ck.tien_kham
    INTO v_benh_nhan_id, v_ngay_kham, v_tien_kham
    FROM ca_kham ck
    WHERE ck.ca_kham_id = p_ca_kham_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'BR07: Khong tim thay ca kham %', p_ca_kham_id;
    END IF;

    -- Tong tien can lam sang, khong tinh dich vu da huy
    SELECT COALESCE(SUM(cd.so_luong * cd.don_gia), 0)
    INTO v_tien_cls
    FROM chi_tiet_chi_dinh cd
    WHERE cd.ca_kham_id = p_ca_kham_id
      AND cd.trang_thai <> 'DA_HUY';

    -- Tong tien thuoc da xuat
    SELECT COALESCE(SUM(ct.so_luong * ct.don_gia), 0)
    INTO v_tien_thuoc
    FROM chi_tiet_don_thuoc ct
    JOIN don_thuoc dt
      ON dt.don_thuoc_id = ct.don_thuoc_id
    WHERE dt.ca_kham_id = p_ca_kham_id
      AND dt.trang_thai = 'DA_XUAT';

    -- Tim muc huong BHYT con hieu luc tai ngay kham
    SELECT COALESCE((
        SELECT th.muc_huong
        FROM the_bhyt th
        WHERE th.benh_nhan_id = v_benh_nhan_id
          AND th.is_active = TRUE
          AND v_ngay_kham BETWEEN th.tu_ngay AND th.den_ngay
        ORDER BY th.den_ngay DESC
        LIMIT 1
    ), 0)
    INTO v_muc_huong;

    -- Chi phi CLS duoc BHYT ho tro
    SELECT COALESCE(SUM(cd.so_luong * cd.don_gia), 0)
    INTO v_cls_bhyt
    FROM chi_tiet_chi_dinh cd
    JOIN dich_vu_cls dv
      ON dv.dich_vu_cls_id = cd.dich_vu_cls_id
    WHERE cd.ca_kham_id = p_ca_kham_id
      AND cd.trang_thai <> 'DA_HUY'
      AND dv.thuoc_bhyt = TRUE;

    -- Chi phi thuoc duoc BHYT ho tro
    SELECT COALESCE(SUM(ct.so_luong * ct.don_gia), 0)
    INTO v_thuoc_bhyt
    FROM chi_tiet_don_thuoc ct
    JOIN don_thuoc dt
      ON dt.don_thuoc_id = ct.don_thuoc_id
    JOIN thuoc t
      ON t.thuoc_id = ct.thuoc_id
    WHERE dt.ca_kham_id = p_ca_kham_id
      AND dt.trang_thai = 'DA_XUAT'
      AND t.thuoc_bhyt = TRUE;

    -- Tinh tong tien duoc BHYT chi tra
    v_tien_bhyt := ROUND(
        (v_cls_bhyt + v_thuoc_bhyt) * v_muc_huong / 100.0,
        2
    );

    -- Tra ket qua
    RETURN QUERY
    SELECT v_tien_kham,
           v_tien_cls,
           v_tien_thuoc,
           v_tien_bhyt;
END;
$$;

COMMENT ON FUNCTION fn_tinh_vien_phi(BIGINT) IS
    'BR07: Tinh tien kham, CLS, thuoc da xuat va BHYT.';


-- ============================================================================
-- 3. BR07 - THU TUC LAP HOA DON
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_lap_hoa_don(
    p_ca_kham_id BIGINT,
    p_thu_ngan_id BIGINT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_trang_thai VARCHAR(20);
    v_ma_hoa_don VARCHAR(25);

    v_tien_kham NUMERIC(12,2);
    v_tien_cls NUMERIC(12,2);
    v_tien_thuoc NUMERIC(12,2);
    v_bhyt_chi_tra NUMERIC(12,2);
    v_tong_tien NUMERIC(12,2);
BEGIN
    -- Kiem tra va khoa ca kham
    SELECT ck.trang_thai
    INTO v_trang_thai
    FROM ca_kham ck
    WHERE ck.ca_kham_id = p_ca_kham_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'BR07: Khong tim thay ca kham %', p_ca_kham_id;
    END IF;

    -- Chi lap hoa don cho ca kham da hoan thanh
    IF v_trang_thai <> 'HOAN_THANH' THEN
        RAISE EXCEPTION
            'BR07: Chi lap hoa don cho ca kham HOAN_THANH';
    END IF;

    -- Kiem tra hoa don con hieu luc
    IF EXISTS (
        SELECT 1
        FROM hoa_don hd
        WHERE hd.ca_kham_id = p_ca_kham_id
          AND hd.trang_thai <> 'DA_HUY'
    ) THEN
        RAISE EXCEPTION
            'BR07: Ca kham % da co hoa don chua huy',
            p_ca_kham_id;
    END IF;

    -- Goi ham tinh vien phi
    SELECT f.tien_kham,
           f.tien_cls,
           f.tien_thuoc,
           f.bhyt_chi_tra
    INTO v_tien_kham,
         v_tien_cls,
         v_tien_thuoc,
         v_bhyt_chi_tra
    FROM fn_tinh_vien_phi(p_ca_kham_id) f;

    -- Tong tien phai thanh toan
    v_tong_tien :=
        v_tien_kham
        + v_tien_cls
        + v_tien_thuoc
        - v_bhyt_chi_tra;

    IF v_tong_tien < 0 THEN
        RAISE EXCEPTION
            'BR07: Tong tien hoa don khong the am';
    END IF;

    -- Sinh ma hoa don
    v_ma_hoa_don :=
        'HD'
        || TO_CHAR(CURRENT_DATE, 'YYMMDD')
        || '-'
        || LPAD(NEXTVAL('seq_hoa_don_ma')::TEXT, 6, '0');

    -- Them hoa don
    INSERT INTO hoa_don (
        ma_hoa_don,
        ca_kham_id,
        thu_ngan_id,
        tien_kham,
        tien_cls,
        tien_thuoc,
        bhyt_chi_tra,
        tong_tien,
        trang_thai,
        ngay_lap,
        ngay_thanh_toan,
        ly_do_huy
    )
    VALUES (
        v_ma_hoa_don,
        p_ca_kham_id,
        p_thu_ngan_id,
        v_tien_kham,
        v_tien_cls,
        v_tien_thuoc,
        v_bhyt_chi_tra,
        v_tong_tien,
        'CHO_THANH_TOAN',
        CURRENT_TIMESTAMP,
        NULL,
        NULL
    );

    RAISE NOTICE
        'Da lap hoa don % cho ca kham %',
        v_ma_hoa_don,
        p_ca_kham_id;
END;
$$;

COMMENT ON PROCEDURE sp_lap_hoa_don(BIGINT, BIGINT) IS
    'BR07: Lap hoa don cho ca kham HOAN_THANH.';


-- ============================================================================
-- 4. BR14 - BAO VE HOA DON
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_kiem_tra_br14_hoa_don()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- Chan xoa hoa don da thanh toan
    IF TG_OP = 'DELETE' THEN
        IF OLD.trang_thai = 'DA_THANH_TOAN' THEN
            RAISE EXCEPTION
                'BR14: Khong duoc xoa hoa don da thanh toan';
        END IF;

        RETURN OLD;
    END IF;

    -- Hoa don da thanh toan khong duoc thay doi
    IF OLD.trang_thai = 'DA_THANH_TOAN' THEN
        RAISE EXCEPTION
            'BR14: Khong duoc thay doi hoa don da thanh toan';
    END IF;

    -- Hoa don da huy khong duoc cap nhat lai
    IF OLD.trang_thai = 'DA_HUY' THEN
        RAISE EXCEPTION
            'BR14: Hoa don da huy khong duoc thay doi';
    END IF;

    -- Chi cho phep giu nguyen hoac chuyen sang DA_THANH_TOAN/DA_HUY
    IF NEW.trang_thai NOT IN (
        'CHO_THANH_TOAN',
        'DA_THANH_TOAN',
        'DA_HUY'
    ) THEN
        RAISE EXCEPTION
            'BR14: Trang thai hoa don khong hop le';
    END IF;

    -- Khong cho phep sua thong tin hoa don khi chuyen trang thai
    IF ROW(
        NEW.ma_hoa_don,
        NEW.ca_kham_id,
        NEW.thu_ngan_id,
        NEW.tien_kham,
        NEW.tien_cls,
        NEW.tien_thuoc,
        NEW.bhyt_chi_tra,
        NEW.tong_tien,
        NEW.ngay_lap
    ) IS DISTINCT FROM ROW(
        OLD.ma_hoa_don,
        OLD.ca_kham_id,
        OLD.thu_ngan_id,
        OLD.tien_kham,
        OLD.tien_cls,
        OLD.tien_thuoc,
        OLD.bhyt_chi_tra,
        OLD.tong_tien,
        OLD.ngay_lap
    ) THEN
        RAISE EXCEPTION
            'BR14: Khong duoc thay doi thong tin hoa don';
    END IF;

    -- Xu ly thanh toan
    IF NEW.trang_thai = 'DA_THANH_TOAN' THEN
        NEW.ngay_thanh_toan :=
            COALESCE(NEW.ngay_thanh_toan, CURRENT_TIMESTAMP);
        NEW.ly_do_huy := NULL;

    ELSIF NEW.trang_thai = 'DA_HUY' THEN
        NEW.ngay_thanh_toan := NULL;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_br14_bao_ve_hoa_don
ON hoa_don;

CREATE TRIGGER trg_br14_bao_ve_hoa_don
BEFORE UPDATE OR DELETE ON hoa_don
FOR EACH ROW
EXECUTE FUNCTION fn_kiem_tra_br14_hoa_don();

COMMENT ON TRIGGER trg_br14_bao_ve_hoa_don ON hoa_don IS
    'BR14: Bao ve hoa don da thanh toan va kiem soat chuyen trang thai.';


-- ============================================================================
-- 5. BR15 - NGAY SINH KHONG DUOC LON HON NGAY HIEN TAI
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_kiem_tra_br15_ngay_sinh()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.ngay_sinh > CURRENT_DATE THEN
        RAISE EXCEPTION
            'BR15: Ngay sinh (%) khong duoc o tuong lai',
            NEW.ngay_sinh;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_br15_ngay_sinh
ON benh_nhan;

CREATE TRIGGER trg_br15_ngay_sinh
BEFORE INSERT OR UPDATE OF ngay_sinh
ON benh_nhan
FOR EACH ROW
EXECUTE FUNCTION fn_kiem_tra_br15_ngay_sinh();

COMMENT ON TRIGGER trg_br15_ngay_sinh ON benh_nhan IS
    'BR15: Tu choi ngay sinh lon hon CURRENT_DATE.';


-- ============================================================================
-- KET THUC V5
-- ============================================================================
