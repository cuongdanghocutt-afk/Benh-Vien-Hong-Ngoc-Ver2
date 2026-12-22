-- ============================================================================
-- V5__hoa_don_va_rang_buoc.sql
-- TV2 - Tuan 3 - DT01
-- BR07: Tinh vien phi va lap hoa don
-- BR14: Bao ve hoa don
-- BR15: Ngay sinh benh nhan khong duoc o tuong lai
-- Phu thuoc V1-V4.
-- ============================================================================

CREATE SEQUENCE IF NOT EXISTS seq_hoa_don_ma
    AS BIGINT START WITH 1 INCREMENT BY 1;


-- ============================================================================
-- 1. BR07 - HAM TINH VIEN PHI
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_tinh_vien_phi(
    p_ca_kham_id BIGINT
)
RETURNS TABLE (
    tien_kham NUMERIC(12,2),
    tien_cls NUMERIC(12,2),
    tien_thuoc NUMERIC(12,2),
    bhyt_chi_tra NUMERIC(12,2)
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_benh_nhan_id BIGINT;
    v_ngay_kham DATE;
    v_muc_huong NUMERIC(5,2) := 0;
    v_cls_bhyt NUMERIC(12,2) := 0;
    v_thuoc_bhyt NUMERIC(12,2) := 0;
    v_tien_bhyt NUMERIC(12,2) := 0;
BEGIN
    SELECT ck.benh_nhan_id,
           ck.thoi_gian_kham::DATE,
           ck.tien_kham
      INTO v_benh_nhan_id, v_ngay_kham, tien_kham
      FROM ca_kham ck
     WHERE ck.ca_kham_id = p_ca_kham_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'BR07: Khong tim thay ca kham %', p_ca_kham_id;
    END IF;

    tien_kham := COALESCE(tien_kham, 0);

    -- Tien CLS, khong tinh chi dinh da huy.
    SELECT COALESCE(SUM(cd.so_luong * cd.don_gia), 0)
      INTO tien_cls
      FROM chi_tiet_chi_dinh cd
     WHERE cd.ca_kham_id = p_ca_kham_id
       AND cd.trang_thai <> 'DA_HUY';

    -- Tien thuoc chi tinh don da xuat.
    SELECT COALESCE(SUM(ct.so_luong * ct.don_gia), 0)
      INTO tien_thuoc
      FROM chi_tiet_don_thuoc ct
      JOIN don_thuoc dt
        ON dt.don_thuoc_id = ct.don_thuoc_id
     WHERE dt.ca_kham_id = p_ca_kham_id
       AND dt.trang_thai = 'DA_XUAT';

    -- Lay muc huong BHYT con hieu luc tai ngay kham.
    SELECT tb.muc_huong
      INTO v_muc_huong
      FROM the_bhyt tb
     WHERE tb.benh_nhan_id = v_benh_nhan_id
       AND tb.is_active = TRUE
       AND v_ngay_kham BETWEEN tb.tu_ngay AND tb.den_ngay
     ORDER BY tb.muc_huong DESC, tb.den_ngay DESC
     LIMIT 1;

    IF NOT FOUND THEN
        v_muc_huong := 0;
    END IF;

    -- CLS thuoc danh muc BHYT.
    SELECT COALESCE(SUM(cd.so_luong * cd.don_gia), 0)
      INTO v_cls_bhyt
      FROM chi_tiet_chi_dinh cd
      JOIN dich_vu_cls dv
        ON dv.dich_vu_cls_id = cd.dich_vu_cls_id
     WHERE cd.ca_kham_id = p_ca_kham_id
       AND cd.trang_thai <> 'DA_HUY'
       AND dv.thuoc_bhyt = TRUE;

    -- Thuoc thuoc danh muc BHYT va da xuat.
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

    v_tien_bhyt :=
        COALESCE(v_cls_bhyt, 0)
        + COALESCE(v_thuoc_bhyt, 0);

    bhyt_chi_tra := ROUND(
        v_tien_bhyt * COALESCE(v_muc_huong, 0) / 100.0,
        2
    );

    tien_cls := COALESCE(tien_cls, 0);
    tien_thuoc := COALESCE(tien_thuoc, 0);

    RETURN NEXT;
END;
$$;

COMMENT ON FUNCTION fn_tinh_vien_phi(BIGINT) IS
    'BR07: Tinh tien kham, CLS, thuoc da xuat va BHYT.';

REVOKE EXECUTE
ON FUNCTION fn_tinh_vien_phi(BIGINT)
FROM PUBLIC;


-- ============================================================================
-- 2. BR07 - THU TUC LAP HOA DON
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_lap_hoa_don(
    p_ca_kham_id BIGINT,
    p_thu_ngan_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_trang_thai_ca VARCHAR(20);
    v_tien_kham NUMERIC(12,2);
    v_tien_cls NUMERIC(12,2);
    v_tien_thuoc NUMERIC(12,2);
    v_bhyt_chi_tra NUMERIC(12,2);
    v_tong_tien NUMERIC(12,2);
    v_ma_hoa_don VARCHAR(25);
    v_error_message TEXT;
    v_error_state TEXT;
BEGIN
    BEGIN
        SELECT ck.trang_thai
          INTO v_trang_thai_ca
          FROM ca_kham ck
         WHERE ck.ca_kham_id = p_ca_kham_id
         FOR UPDATE;

        IF NOT FOUND THEN
            RAISE EXCEPTION
                'BR07: Khong tim thay ca kham %', p_ca_kham_id;
        END IF;

        IF v_trang_thai_ca <> 'HOAN_THANH' THEN
            RAISE EXCEPTION
                'BR07: Chi lap hoa don khi ca kham HOAN_THANH';
        END IF;

        IF p_thu_ngan_id IS NULL
           OR NOT EXISTS (
                SELECT 1
                  FROM nhan_vien nv
                 WHERE nv.nhan_vien_id = p_thu_ngan_id
                   AND nv.is_active = TRUE
           )
        THEN
            RAISE EXCEPTION
                'BR07: Thu ngan khong ton tai hoac da ngung hoat dong';
        END IF;

        IF EXISTS (
            SELECT 1
              FROM hoa_don hd
             WHERE hd.ca_kham_id = p_ca_kham_id
               AND hd.trang_thai <> 'DA_HUY'
        ) THEN
            RAISE EXCEPTION
                'BR07: Ca kham da co hoa don chua huy';
        END IF;

        SELECT f.tien_kham,
               f.tien_cls,
               f.tien_thuoc,
               f.bhyt_chi_tra
          INTO v_tien_kham,
               v_tien_cls,
               v_tien_thuoc,
               v_bhyt_chi_tra
          FROM fn_tinh_vien_phi(p_ca_kham_id) f;

        v_tong_tien :=
            v_tien_kham
            + v_tien_cls
            + v_tien_thuoc
            - v_bhyt_chi_tra;

        IF v_tong_tien < 0 THEN
            RAISE EXCEPTION
                'BR07: Tong tien hoa don khong the am';
        END IF;

        v_ma_hoa_don :=
            'HD'
            || TO_CHAR(CURRENT_DATE, 'YYMMDD')
            || '-'
            || LPAD(NEXTVAL('seq_hoa_don_ma')::TEXT, 6, '0');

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

        RAISE NOTICE 'Da lap hoa don %', v_ma_hoa_don;

    EXCEPTION
        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS
                v_error_message = MESSAGE_TEXT,
                v_error_state = RETURNED_SQLSTATE;

            RAISE EXCEPTION
                USING
                    ERRCODE = v_error_state,
                    MESSAGE = v_error_message;
    END;
END;
$$;

COMMENT ON PROCEDURE sp_lap_hoa_don(BIGINT, BIGINT) IS
    'BR07: Lap hoa don cho ca kham HOAN_THANH.';

REVOKE EXECUTE
ON PROCEDURE sp_lap_hoa_don(BIGINT, BIGINT)
FROM PUBLIC;


-- ============================================================================
-- 3. BR14 - BAO VE HOA DON
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_kiem_tra_br14_hoa_don()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- Chan xoa hoa don da thanh toan.
    IF TG_OP = 'DELETE' THEN
        IF OLD.trang_thai = 'DA_THANH_TOAN' THEN
            RAISE EXCEPTION
                'BR14: Khong duoc xoa hoa don da thanh toan';
        END IF;

        IF OLD.trang_thai = 'DA_HUY' THEN
            RAISE EXCEPTION
                'BR14: Khong duoc xoa hoa don da huy';
        END IF;

        RETURN OLD;
    END IF;

    -- Hoa don da thanh toan khong duoc sua.
    IF OLD.trang_thai = 'DA_THANH_TOAN' THEN
        RAISE EXCEPTION
            'BR14: Khong duoc sua hoa don da thanh toan';
    END IF;

    -- Hoa don da huy khong duoc sua.
    IF OLD.trang_thai = 'DA_HUY' THEN
        RAISE EXCEPTION
            'BR14: Khong duoc sua hoa don da huy';
    END IF;

    IF NEW.trang_thai NOT IN (
        'DA_THANH_TOAN',
        'DA_HUY'
    ) THEN
        RAISE EXCEPTION
            'BR14: Hoa don CHO_THANH_TOAN chi duoc chuyen sang DA_THANH_TOAN hoac DA_HUY';
    END IF;

    -- Khi thanh toan: khong khoa thu_ngan_id.
    IF NEW.trang_thai = 'DA_THANH_TOAN' THEN

        IF ROW(
            NEW.hoa_don_id,
            NEW.ma_hoa_don,
            NEW.ca_kham_id,
            NEW.tien_kham,
            NEW.tien_cls,
            NEW.tien_thuoc,
            NEW.bhyt_chi_tra,
            NEW.tong_tien,
            NEW.ngay_lap
        ) IS DISTINCT FROM ROW(
            OLD.hoa_don_id,
            OLD.ma_hoa_don,
            OLD.ca_kham_id,
            OLD.tien_kham,
            OLD.tien_cls,
            OLD.tien_thuoc,
            OLD.bhyt_chi_tra,
            OLD.tong_tien,
            OLD.ngay_lap
        ) THEN
            RAISE EXCEPTION
                'BR14: Khong duoc sua thong tin hoa don khi thanh toan';
        END IF;

        NEW.ngay_thanh_toan :=
            COALESCE(NEW.ngay_thanh_toan, CURRENT_TIMESTAMP);

        NEW.ly_do_huy := NULL;

    ELSE
        -- Khi huy: van khong cho thay doi thu_ngan_id.
        IF ROW(
            NEW.hoa_don_id,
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
            OLD.hoa_don_id,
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
                'BR14: Khong duoc sua thong tin hoa don khi huy';
        END IF;

        -- Bat buoc co ly do huy.
        IF NEW.ly_do_huy IS NULL
           OR BTRIM(NEW.ly_do_huy) = '' THEN
            RAISE EXCEPTION
                'BR14: Ly do huy hoa don khong duoc de trong';
        END IF;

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


-- ============================================================================
-- 4. BR15 - NGAY SINH KHONG DUOC O TUONG LAI
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_kiem_tra_br15_ngay_sinh()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.ngay_sinh > CURRENT_DATE THEN
        RAISE EXCEPTION
            'BR15: Ngay sinh khong duoc o tuong lai';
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


-- ============================================================================
-- COMMENT
-- ============================================================================

COMMENT ON TRIGGER trg_br14_bao_ve_hoa_don ON hoa_don IS
    'BR14: Bao ve hoa don da thanh toan va hoa don da huy; bat buoc ly do huy.';

COMMENT ON TRIGGER trg_br15_ngay_sinh ON benh_nhan IS
    'BR15: Ngay sinh khong duoc lon hon ngay hien tai.';

-- ============================================================================
-- KET THUC V5
-- ============================================================================