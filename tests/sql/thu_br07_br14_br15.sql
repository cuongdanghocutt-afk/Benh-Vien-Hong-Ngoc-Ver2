
-- ============================================================================
-- tests/sql/thu_br07_br14_br15.sql
-- DT01 - KIEM THU BR07, BR14, BR15
-- Yeu cau: da chay V1 -> V5 va seed 01_danh_muc.sql
-- Du lieu kiem thu duoc tao trong transaction va ROLLBACK cuoi file.
-- Chay TOAN BO file bang Execute SQL Script (Alt + X).
-- ============================================================================

BEGIN;

DO $$
DECLARE
    v_bn_id          BIGINT;
    v_bs_id          BIGINT;
    v_khoa_id        BIGINT;
    v_thu_ngan_id    BIGINT;

    v_ca_id          BIGINT;
    v_hd_id          BIGINT;

    v_cls_bhyt_id    BIGINT;
    v_cls_huy_id     BIGINT;

    v_fn             RECORD;
    v_ma_suffix      TEXT := txid_current()::TEXT;

BEGIN
    -- =========================================================
    -- 1. LAY DU LIEU DANH MUC
    -- =========================================================

    -- Lay bac si NV0002
    SELECT nhan_vien_id
    INTO v_bs_id
    FROM nhan_vien
    WHERE ma_nhan_vien = 'NV0002'
      AND is_active = TRUE
    LIMIT 1;

    -- Lay thu ngan NV0009
    SELECT nhan_vien_id
    INTO v_thu_ngan_id
    FROM nhan_vien
    WHERE ma_nhan_vien = 'NV0009'
      AND is_active = TRUE
    LIMIT 1;

    -- Lay khoa Noi
    SELECT khoa_phong_id
    INTO v_khoa_id
    FROM khoa_phong
    WHERE ma_khoa = 'KHOA_NOI'
      AND is_active = TRUE
    LIMIT 1;

    -- Lay CLS001 co BHYT
    SELECT dich_vu_cls_id
    INTO v_cls_bhyt_id
    FROM dich_vu_cls
    WHERE ma_dich_vu = 'CLS001'
      AND thuoc_bhyt = TRUE
    LIMIT 1;

    -- Lay CLS010 de kiem tra dich vu da huy
    SELECT dich_vu_cls_id
    INTO v_cls_huy_id
    FROM dich_vu_cls
    WHERE ma_dich_vu = 'CLS010'
    LIMIT 1;

    -- Kiem tra du lieu danh muc
    IF v_bs_id IS NULL
       OR v_thu_ngan_id IS NULL
       OR v_khoa_id IS NULL
       OR v_cls_bhyt_id IS NULL
       OR v_cls_huy_id IS NULL
    THEN
        RAISE EXCEPTION
            'THIEU DU LIEU: kiem tra NV0002, NV0009, KHOA_NOI, CLS001, CLS010 trong seed 01_danh_muc.sql';
    END IF;

    RAISE NOTICE 'Da tim thay du lieu danh muc';

    -- =========================================================
    -- 2. BR15 - TRUONG HOP HOP LE
    -- Ngay sinh trong qua khu duoc chap nhan
    -- =========================================================

    INSERT INTO benh_nhan (
        ma_benh_nhan,
        ho_ten,
        ngay_sinh,
        gioi_tinh
    )
    VALUES (
        'TSTBN' || v_ma_suffix,
        'Benh nhan kiem thu V5',
        CURRENT_DATE - 30,
        'NAM'
    )
    RETURNING benh_nhan_id INTO v_bn_id;

    RAISE NOTICE 'PASS BR15: Chap nhan ngay sinh trong qua khu';

    -- =========================================================
    -- 3. BR15 - TRUONG HOP KHONG HOP LE
    -- Ngay sinh trong tuong lai phai bi chan
    -- =========================================================

    BEGIN
        UPDATE benh_nhan
        SET ngay_sinh = CURRENT_DATE + 1
        WHERE benh_nhan_id = v_bn_id;

        -- Neu UPDATE thanh cong thi bai test that bai
        RAISE EXCEPTION
            'TEST FAIL BR15: Ngay sinh trong tuong lai khong bi chan';

    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'TEST FAIL BR15:%' THEN
                RAISE;
            END IF;

            IF SQLERRM NOT LIKE 'BR15:%' THEN
                RAISE;
            END IF;

            RAISE NOTICE 'PASS BR15: Da chan ngay sinh trong tuong lai';
    END;

    -- =========================================================
    -- 4. TAO THE BHYT CON HAN, MUC HUONG 80%
    -- =========================================================

    INSERT INTO the_bhyt (
        benh_nhan_id,
        ma_bhyt,
        muc_huong,
        tu_ngay,
        den_ngay,
        is_active
    )
    VALUES (
        v_bn_id,
        'ZZ' || LPAD(v_ma_suffix, 13, '0'),
        80.00,
        CURRENT_DATE - 365,
        CURRENT_DATE + 365,
        TRUE
    );

    -- =========================================================
    -- 5. TAO CA KHAM HOAN THANH
    --
    -- Tien kham: 200.000
    -- CLS001: 2 x 120.000 = 240.000 (BHYT)
    -- CLS010: 1 x 650.000 = 650.000 (DA_HUY, khong tinh)
    --
    -- BHYT chi tra: 240.000 x 80% = 192.000
    -- Tong tien: 200.000 + 240.000 - 192.000 = 248.000
    -- =========================================================

    INSERT INTO ca_kham (
        ma_ca_kham,
        benh_nhan_id,
        bac_si_id,
        khoa_phong_id,
        thoi_gian_kham,
        tien_kham,
        trang_thai
    )
    VALUES (
        'TST-CK-' || v_ma_suffix,
        v_bn_id,
        v_bs_id,
        v_khoa_id,
        CURRENT_TIMESTAMP,
        200000,
        'HOAN_THANH'
    )
    RETURNING ca_kham_id INTO v_ca_id;

    -- Them chi tiet CLS
    INSERT INTO chi_tiet_chi_dinh (
        ca_kham_id,
        dich_vu_cls_id,
        so_luong,
        don_gia,
        trang_thai
    )
    VALUES
        (v_ca_id, v_cls_bhyt_id, 2, 120000, 'CO_KET_QUA'),
        (v_ca_id, v_cls_huy_id, 1, 650000, 'DA_HUY');

    RAISE NOTICE 'Da tao ca kham kiem thu: %', v_ca_id;

    -- =========================================================
    -- 6. BR07 - KIEM TRA HAM TINH VIEN PHI
    -- =========================================================

    SELECT *
    INTO v_fn
    FROM fn_tinh_vien_phi(v_ca_id);

    IF v_fn.tien_kham <> 200000
       OR v_fn.tien_cls <> 240000
       OR v_fn.tien_thuoc <> 0
       OR v_fn.bhyt_chi_tra <> 192000
    THEN
        RAISE EXCEPTION
            'TEST FAIL BR07: Kham=%, CLS=%, Thuoc=%, BHYT=%',
            v_fn.tien_kham,
            v_fn.tien_cls,
            v_fn.tien_thuoc,
            v_fn.bhyt_chi_tra;
    END IF;

    RAISE NOTICE
        'PASS BR07: Ham tinh vien phi dung';

    -- =========================================================
    -- 7. BR07 - LAP HOA DON LAN DAU
    -- =========================================================

    CALL sp_lap_hoa_don(v_ca_id, v_thu_ngan_id);

    -- Lay hoa don vua tao
    SELECT hoa_don_id
    INTO v_hd_id
    FROM hoa_don
    WHERE ca_kham_id = v_ca_id
      AND trang_thai <> 'DA_HUY'
    LIMIT 1;

    IF v_hd_id IS NULL THEN
        RAISE EXCEPTION
            'TEST FAIL BR07: Khong tao duoc hoa don';
    END IF;

    -- Kiem tra cac khoan tien tren hoa don
    IF NOT EXISTS (
        SELECT 1
        FROM hoa_don
        WHERE hoa_don_id = v_hd_id
          AND tien_kham = 200000
          AND tien_cls = 240000
          AND tien_thuoc = 0
          AND bhyt_chi_tra = 192000
          AND tong_tien = 248000
          AND trang_thai = 'CHO_THANH_TOAN'
    ) THEN
        RAISE EXCEPTION
            'TEST FAIL BR07: So tien hoa don khong dung';
    END IF;

    RAISE NOTICE
        'PASS BR07: Lap hoa don dung, tong tien = 248000';

    -- =========================================================
    -- 8. BR07 - LAP HOA DON LAN HAI
    -- Phai bi chan vi ca kham da co hoa don
    -- =========================================================

    BEGIN
        CALL sp_lap_hoa_don(v_ca_id, v_thu_ngan_id);

        RAISE EXCEPTION
            'TEST FAIL BR07: Lap hoa don trung khong bi chan';

    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'TEST FAIL BR07:%' THEN
                RAISE;
            END IF;

            IF SQLERRM NOT LIKE 'BR07:%' THEN
                RAISE;
            END IF;

            RAISE NOTICE
                'PASS BR07: Da chan lap hoa don trung';
    END;

    -- =========================================================
    -- 9. BR14 - TRUONG HOP HOP LE
    -- Chuyen CHO_THANH_TOAN sang DA_THANH_TOAN
    -- =========================================================

    UPDATE hoa_don
    SET trang_thai = 'DA_THANH_TOAN'
    WHERE hoa_don_id = v_hd_id;

    IF NOT EXISTS (
        SELECT 1
        FROM hoa_don
        WHERE hoa_don_id = v_hd_id
          AND trang_thai = 'DA_THANH_TOAN'
          AND ngay_thanh_toan IS NOT NULL
    ) THEN
        RAISE EXCEPTION
            'TEST FAIL BR14: Khong chuyen duoc sang DA_THANH_TOAN';
    END IF;

    RAISE NOTICE
        'PASS BR14: CHO_THANH_TOAN -> DA_THANH_TOAN';

    -- =========================================================
    -- 10. BR14 - KHONG CHO SUA HOA DON DA THANH TOAN
    -- =========================================================

    BEGIN
        UPDATE hoa_don
        SET tien_kham = tien_kham + 1
        WHERE hoa_don_id = v_hd_id;

        RAISE EXCEPTION
            'TEST FAIL BR14: UPDATE hoa don da thanh toan khong bi chan';

    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'TEST FAIL BR14:%' THEN
                RAISE;
            END IF;

            IF SQLERRM NOT LIKE 'BR14:%' THEN
                RAISE;
            END IF;

            RAISE NOTICE
                'PASS BR14: Da chan UPDATE hoa don DA_THANH_TOAN';
    END;

    -- =========================================================
    -- 11. BR14 - KHONG CHO XOA HOA DON DA THANH TOAN
    -- =========================================================

    BEGIN
        DELETE FROM hoa_don
        WHERE hoa_don_id = v_hd_id;

        RAISE EXCEPTION
            'TEST FAIL BR14: DELETE hoa don da thanh toan khong bi chan';

    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'TEST FAIL BR14:%' THEN
                RAISE;
            END IF;

            IF SQLERRM NOT LIKE 'BR14:%' THEN
                RAISE;
            END IF;

            RAISE NOTICE
                'PASS BR14: Da chan DELETE hoa don DA_THANH_TOAN';
    END;

    RAISE NOTICE
        'HOAN TAT: Tat ca kiem thu BR07, BR14, BR15 deu PASS.';

END;
$$;

-- Huy du lieu kiem thu, khong de lai ban ghi tam
ROLLBACK;
