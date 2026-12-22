-- DT01 - TV2 - TUAN 3
-- FILE: tests/sql/thu_br07_br14_br15.sql
--
-- Kiem thu:
-- BR02: Chi dinh CLS khi ca kham DANG_KHAM
-- BR03: Kiem tra ton kho khi ke don
-- BR07: Tinh vien phi va lap hoa don
-- BR14: Bao ve hoa don
-- BR15: Chan ngay sinh tuong lai
--
-- Dieu kien: Da chay V1 -> V5 va seed 01_danh_muc.sql.
-- Chay toan bo file bang Execute SQL Script (Alt + X).
-- Du lieu kiem thu duoc ROLLBACK o cuoi file.

BEGIN;

DO $$
DECLARE
    v_bn_id             BIGINT;
    v_bs_id             BIGINT;
    v_duoc_si_id        BIGINT;
    v_thu_ngan_id       BIGINT;
    v_khoa_id           BIGINT;
    v_ncc_id            BIGINT;

    v_phieu_nhap_id     BIGINT;
    v_lo_t001_id        BIGINT;
    v_lo_t003_id        BIGINT;

    v_ca_id             BIGINT;
    v_don_id            BIGINT;

    v_hd_id             BIGINT;
    v_hd_moi_id         BIGINT;

    v_cls_bhyt_id       BIGINT;
    v_cls_huy_id        BIGINT;

    v_thuoc_t001_id     BIGINT;
    v_thuoc_t003_id     BIGINT;

    v_fn                RECORD;
    v_suffix            TEXT := txid_current()::TEXT;

BEGIN

    --------------------------------------------------------------------------
    -- 0. RESET NGUOI DUNG UNG DUNG
    --------------------------------------------------------------------------

    PERFORM set_config('app.current_user_id', '', TRUE);

    --------------------------------------------------------------------------
    -- 1. LAY DUNG MA KHOA, NHAN VIEN VA DANH MUC
    --------------------------------------------------------------------------

    SELECT khoa_phong_id
      INTO v_khoa_id
      FROM khoa_phong
     WHERE ma_khoa = 'KHOA_NOI'
       AND is_active = TRUE;

    SELECT nhan_vien_id
      INTO v_bs_id
      FROM nhan_vien
     WHERE ma_nhan_vien = 'NV0002'
       AND is_active = TRUE;

    SELECT nhan_vien_id
      INTO v_duoc_si_id
      FROM nhan_vien
     WHERE ma_nhan_vien = 'NV0005'
       AND is_active = TRUE;

    SELECT nhan_vien_id
      INTO v_thu_ngan_id
      FROM nhan_vien
     WHERE ma_nhan_vien = 'NV0009'
       AND is_active = TRUE;

    SELECT nha_cung_cap_id
      INTO v_ncc_id
      FROM nha_cung_cap
     WHERE is_active = TRUE
     ORDER BY nha_cung_cap_id
     LIMIT 1;

    SELECT dich_vu_cls_id
      INTO v_cls_bhyt_id
      FROM dich_vu_cls
     WHERE ma_dich_vu = 'CLS001'
       AND is_active = TRUE;

    SELECT dich_vu_cls_id
      INTO v_cls_huy_id
      FROM dich_vu_cls
     WHERE ma_dich_vu = 'CLS010'
       AND is_active = TRUE;

    SELECT thuoc_id
      INTO v_thuoc_t001_id
      FROM thuoc
     WHERE ma_thuoc = 'T001'
       AND thuoc_bhyt = TRUE
       AND is_active = TRUE;

    SELECT thuoc_id
      INTO v_thuoc_t003_id
      FROM thuoc
     WHERE ma_thuoc = 'T003'
       AND thuoc_bhyt = FALSE
       AND is_active = TRUE;

    IF v_khoa_id IS NULL
       OR v_bs_id IS NULL
       OR v_duoc_si_id IS NULL
       OR v_thu_ngan_id IS NULL
       OR v_ncc_id IS NULL
       OR v_cls_bhyt_id IS NULL
       OR v_cls_huy_id IS NULL
       OR v_thuoc_t001_id IS NULL
       OR v_thuoc_t003_id IS NULL
    THEN
        RAISE EXCEPTION
            'THIEU SEED: Kiem tra KHOA_NOI, NV0002, NV0005, NV0009, nha cung cap, CLS001, CLS010, T001, T003.';
    END IF;

    RAISE NOTICE
        'PASS: Lay dung KHOA_NOI, NV0002, NV0005, NV0009';

    --------------------------------------------------------------------------
    -- 2. BR15 - TAO BENH NHAN CO NGAY SINH HOP LE
    --------------------------------------------------------------------------

    INSERT INTO benh_nhan (
        ma_benh_nhan,
        ho_ten,
        ngay_sinh,
        gioi_tinh
    )
    VALUES (
        'TSTBN' || v_suffix,
        'Benh nhan kiem thu BR15',
        CURRENT_DATE - 30,
        'NAM'
    )
    RETURNING benh_nhan_id INTO v_bn_id;

    RAISE NOTICE 'PASS BR15: Chap nhan ngay sinh hop le';

    --------------------------------------------------------------------------
    -- 3. BR15 - INSERT NGAY SINH TUONG LAI PHAI BI CHAN
    --------------------------------------------------------------------------

    BEGIN
        INSERT INTO benh_nhan (
            ma_benh_nhan,
            ho_ten,
            ngay_sinh,
            gioi_tinh
        )
        VALUES (
            'TSTFUT' || v_suffix,
            'Benh nhan ngay sinh tuong lai',
            CURRENT_DATE + 1,
            'NAM'
        );

        RAISE EXCEPTION
            'TEST FAIL BR15: Cho phep INSERT ngay sinh tuong lai';

    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'TEST FAIL BR15:%' THEN
                RAISE;
            END IF;

            IF SQLERRM NOT LIKE 'BR15:%' THEN
                RAISE;
            END IF;

            RAISE NOTICE
                'PASS BR15: Chan INSERT ngay sinh tuong lai';
    END;

    --------------------------------------------------------------------------
    -- 4. BR15 - UPDATE NGAY SINH TUONG LAI PHAI BI CHAN
    --------------------------------------------------------------------------

    BEGIN
        UPDATE benh_nhan
           SET ngay_sinh = CURRENT_DATE + 1
         WHERE benh_nhan_id = v_bn_id;

        RAISE EXCEPTION
            'TEST FAIL BR15: Cho phep UPDATE ngay sinh tuong lai';

    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'TEST FAIL BR15:%' THEN
                RAISE;
            END IF;

            IF SQLERRM NOT LIKE 'BR15:%' THEN
                RAISE;
            END IF;

            RAISE NOTICE
                'PASS BR15: Chan UPDATE ngay sinh tuong lai';
    END;

    --------------------------------------------------------------------------
    -- 5. TAO THE BHYT CON HAN, MUC HUONG 80%
    --------------------------------------------------------------------------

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
        'ZZ' || LPAD(v_suffix, 13, '0'),
        80.00,
        CURRENT_DATE - 365,
        CURRENT_DATE + 365,
        TRUE
    );

    --------------------------------------------------------------------------
    -- 6. TAO PHIEU NHAP TAM VA LO THUOC T001, T003
    --------------------------------------------------------------------------

    INSERT INTO phieu_nhap_kho (
        ma_phieu_nhap,
        nha_cung_cap_id,
        nguoi_nhap_id,
        ngay_nhap,
        ghi_chu
    )
    VALUES (
        'TST-PN-' || v_suffix,
        v_ncc_id,
        v_duoc_si_id,
        CURRENT_TIMESTAMP,
        'Phieu nhap tam kiem thu BR03 BR07'
    )
    RETURNING phieu_nhap_id INTO v_phieu_nhap_id;

    INSERT INTO lo_thuoc (
        thuoc_id,
        so_lo,
        ngay_san_xuat,
        han_su_dung,
        so_luong_ton
    )
    VALUES (
        v_thuoc_t001_id,
        'TST-T001-' || v_suffix,
        CURRENT_DATE - 30,
        CURRENT_DATE + 365,
        100
    )
    RETURNING lo_thuoc_id INTO v_lo_t001_id;

    INSERT INTO lo_thuoc (
        thuoc_id,
        so_lo,
        ngay_san_xuat,
        han_su_dung,
        so_luong_ton
    )
    VALUES (
        v_thuoc_t003_id,
        'TST-T003-' || v_suffix,
        CURRENT_DATE - 30,
        CURRENT_DATE + 365,
        100
    )
    RETURNING lo_thuoc_id INTO v_lo_t003_id;

    INSERT INTO chi_tiet_phieu_nhap (
        phieu_nhap_id,
        lo_thuoc_id,
        so_luong_nhap,
        gia_nhap
    )
    VALUES (
        v_phieu_nhap_id,
        v_lo_t001_id,
        100,
        1000
    );

    INSERT INTO chi_tiet_phieu_nhap (
        phieu_nhap_id,
        lo_thuoc_id,
        so_luong_nhap,
        gia_nhap
    )
    VALUES (
        v_phieu_nhap_id,
        v_lo_t003_id,
        100,
        1000
    );

    RAISE NOTICE
        'PASS BR03: Da tao lo T001 va T003, moi lo ton 100';

    --------------------------------------------------------------------------
    -- 7. TAO CA KHAM DANG_KHAM
    --------------------------------------------------------------------------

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
        'TST-CK-' || v_suffix,
        v_bn_id,
        v_bs_id,
        v_khoa_id,
        CURRENT_TIMESTAMP,
        200000,
        'DANG_KHAM'
    )
    RETURNING ca_kham_id INTO v_ca_id;

    --------------------------------------------------------------------------
    -- 8. BR07 - KHONG DUOC LAP HOA DON KHI CA KHAM DANG_KHAM
    --------------------------------------------------------------------------

    BEGIN
        CALL sp_lap_hoa_don(v_ca_id, v_thu_ngan_id);

        RAISE EXCEPTION
            'TEST FAIL BR07: Cho phep lap hoa don khi ca kham DANG_KHAM';

    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'TEST FAIL BR07:%' THEN
                RAISE;
            END IF;

            IF SQLERRM NOT LIKE 'BR07:%' THEN
                RAISE;
            END IF;

            RAISE NOTICE
                'PASS BR07: Chan lap hoa don khi ca kham DANG_KHAM';
    END;

    --------------------------------------------------------------------------
    -- BO SUNG TON KHO TAM THEO REVIEWER
    -- T001 va T003 co ton kho de kiem thu BR03.
    -- Nam trong BEGIN ... ROLLBACK nen du lieu tu dong duoc xoa.
    --------------------------------------------------------------------------

    INSERT INTO lo_thuoc (
        thuoc_id,
        so_lo,
        ngay_san_xuat,
        han_su_dung,
        so_luong_ton
    )
    VALUES
        (
            v_thuoc_t001_id,
            'TST-T001-BR03-' || v_suffix,
            CURRENT_DATE - 30,
            CURRENT_DATE + 365,
            100
        ),
        (
            v_thuoc_t003_id,
            'TST-T003-BR03-' || v_suffix,
            CURRENT_DATE - 30,
            CURRENT_DATE + 365,
            100
        );

    --------------------------------------------------------------------------
    -- 9. BR02 - CHI DINH CLS KHI CA KHAM DANG_KHAM
    --------------------------------------------------------------------------

    INSERT INTO chi_tiet_chi_dinh (
        ca_kham_id,
        dich_vu_cls_id,
        so_luong,
        don_gia,
        trang_thai
    )
    VALUES
        (
            v_ca_id,
            v_cls_bhyt_id,
            2,
            120000,
            'CO_KET_QUA'
        ),
        (
            v_ca_id,
            v_cls_huy_id,
            1,
            650000,
            'DA_HUY'
        );

    RAISE NOTICE
        'PASS BR02: Them chi dinh CLS khi ca kham DANG_KHAM';

    --------------------------------------------------------------------------
    -- 10. TAO DON THUOC KHI CA KHAM DANG_KHAM
    --------------------------------------------------------------------------

    INSERT INTO don_thuoc (
        ma_don_thuoc,
        ca_kham_id,
        bac_si_id,
        trang_thai
    )
    VALUES (
        'TST-DT-' || v_suffix,
        v_ca_id,
        v_bs_id,
        'CHO_XUAT'
    )
    RETURNING don_thuoc_id INTO v_don_id;

    --------------------------------------------------------------------------
    -- 11. BR03 - THEM T001 VA T003 VAO DON THUOC
    --------------------------------------------------------------------------

    INSERT INTO chi_tiet_don_thuoc (
        don_thuoc_id,
        thuoc_id,
        so_luong,
        don_gia,
        lieu_dung,
        so_ngay_dung,
        cach_dung
    )
    VALUES
        (
            v_don_id,
            v_thuoc_t001_id,
            2,
            1500,
            '1 vien moi lan',
            2,
            'Uong sau an'
        ),
        (
            v_don_id,
            v_thuoc_t003_id,
            1,
            1000,
            '1 vien moi lan',
            1,
            'Uong sau an'
        );

    RAISE NOTICE
        'PASS BR03: Ke don T001 va T003 khong vuot ton kho';

    --------------------------------------------------------------------------
    -- 12. CHUYEN CA KHAM SANG HOAN_THANH
    --------------------------------------------------------------------------

    UPDATE ca_kham
       SET trang_thai = 'HOAN_THANH'
     WHERE ca_kham_id = v_ca_id;

    --------------------------------------------------------------------------
    -- 13. CHUYEN DON THUOC SANG DA_XUAT
    --------------------------------------------------------------------------

    UPDATE don_thuoc
       SET trang_thai = 'DA_XUAT',
           duoc_si_xuat_id = v_duoc_si_id,
           thoi_gian_xuat = CURRENT_TIMESTAMP
     WHERE don_thuoc_id = v_don_id;

    --------------------------------------------------------------------------
    -- 14. BR07 - KIEM TRA HAM TINH VIEN PHI
    --
    -- Tien kham: 200000
    -- CLS001: 2 x 120000 = 240000
    -- CLS010: DA_HUY, khong tinh
    -- T001: 2 x 1500 = 3000
    -- T003: 1 x 1000 = 1000
    -- Tong tien thuoc: 4000
    -- BHYT: (240000 + 3000) x 80% = 194400
    -- Tong tien: 200000 + 240000 + 4000 - 194400 = 249600
    --------------------------------------------------------------------------

    SELECT *
      INTO v_fn
      FROM fn_tinh_vien_phi(v_ca_id);

    IF v_fn.tien_kham <> 200000
       OR v_fn.tien_cls <> 240000
       OR v_fn.tien_thuoc <> 4000
       OR v_fn.bhyt_chi_tra <> 194400
    THEN
        RAISE EXCEPTION
            'TEST FAIL BR07: Kham %, CLS %, thuoc %, BHYT %',
            v_fn.tien_kham,
            v_fn.tien_cls,
            v_fn.tien_thuoc,
            v_fn.bhyt_chi_tra;
    END IF;

    RAISE NOTICE
        'PASS BR07: T003 khong duoc BHYT chi tra';

    --------------------------------------------------------------------------
    -- 15. BR07 - LAP HOA DON HOP LE
    --------------------------------------------------------------------------

    CALL sp_lap_hoa_don(v_ca_id, v_thu_ngan_id);

    SELECT hoa_don_id
      INTO v_hd_id
      FROM hoa_don
     WHERE ca_kham_id = v_ca_id
       AND trang_thai = 'CHO_THANH_TOAN';

    IF v_hd_id IS NULL THEN
        RAISE EXCEPTION
            'TEST FAIL BR07: Khong tim thay hoa don vua lap';
    END IF;

    IF NOT EXISTS (
        SELECT 1
          FROM hoa_don
         WHERE hoa_don_id = v_hd_id
           AND tien_kham = 200000
           AND tien_cls = 240000
           AND tien_thuoc = 4000
           AND bhyt_chi_tra = 194400
           AND tong_tien = 249600
    ) THEN
        RAISE EXCEPTION
            'TEST FAIL BR07: Sai so tien hoa don';
    END IF;

    RAISE NOTICE
        'PASS BR07: Lap hoa don dung, tong tien 249600';

    --------------------------------------------------------------------------
    -- 16. BR07 - CHAN LAP HOA DON TRUNG
    --------------------------------------------------------------------------

    BEGIN
        CALL sp_lap_hoa_don(v_ca_id, v_thu_ngan_id);

        RAISE EXCEPTION
            'TEST FAIL BR07: Cho phep lap hoa don trung';

    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'TEST FAIL BR07:%' THEN
                RAISE;
            END IF;

            IF SQLERRM NOT LIKE 'BR07:%' THEN
                RAISE;
            END IF;

            RAISE NOTICE
                'PASS BR07: Chan lap hoa don trung';
    END;

    
    --------------------------------------------------------------------------
    -- 17. BR14 - HUY HOA DON HOP LE
    --
    -- Cho phep chuyen hoa don CHO_THANH_TOAN sang DA_HUY.
    --------------------------------------------------------------------------

    UPDATE hoa_don
       SET trang_thai = 'DA_HUY',
           ly_do_huy = 'Khach hang yeu cau huy hoa don'
     WHERE hoa_don_id = v_hd_id;

    IF NOT EXISTS (
        SELECT 1
          FROM hoa_don
         WHERE hoa_don_id = v_hd_id
           AND trang_thai = 'DA_HUY'
    ) THEN
        RAISE EXCEPTION
            'TEST FAIL BR14: Khong huy duoc hoa don';
    END IF;

    RAISE NOTICE
        'PASS BR14: CHO_THANH_TOAN -> DA_HUY';


    --------------------------------------------------------------------------
    -- 18. BR07 - LAP LAI HOA DON SAU KHI HOA DON CU DA HUY
    --------------------------------------------------------------------------

    CALL sp_lap_hoa_don(v_ca_id, v_thu_ngan_id);

    SELECT hoa_don_id
      INTO v_hd_moi_id
      FROM hoa_don
     WHERE ca_kham_id = v_ca_id
       AND trang_thai = 'CHO_THANH_TOAN';

    IF v_hd_moi_id IS NULL OR v_hd_moi_id = v_hd_id THEN
        RAISE EXCEPTION
            'TEST FAIL BR07: Khong lap duoc hoa don moi sau khi huy';
    END IF;

    RAISE NOTICE
        'PASS BR07: Lap hoa don moi sau khi hoa don cu DA_HUY';


    --------------------------------------------------------------------------
    -- 19. BR14 - CHO_THANH_TOAN SANG DA_THANH_TOAN
    --------------------------------------------------------------------------

    UPDATE hoa_don
       SET trang_thai = 'DA_THANH_TOAN'
     WHERE hoa_don_id = v_hd_moi_id;

    IF NOT EXISTS (
        SELECT 1
          FROM hoa_don
         WHERE hoa_don_id = v_hd_moi_id
           AND trang_thai = 'DA_THANH_TOAN'
           AND ngay_thanh_toan IS NOT NULL
    ) THEN
        RAISE EXCEPTION
            'TEST FAIL BR14: Khong chuyen duoc sang DA_THANH_TOAN';
    END IF;

    RAISE NOTICE
        'PASS BR14: CHO_THANH_TOAN -> DA_THANH_TOAN';


    --------------------------------------------------------------------------
    -- 20. BR14 - HOA DON DA THANH TOAN KHONG DUOC UPDATE
    --------------------------------------------------------------------------

    BEGIN

        UPDATE hoa_don
           SET tong_tien = tong_tien + 1
         WHERE hoa_don_id = v_hd_moi_id;

        RAISE EXCEPTION
            'TEST FAIL BR14: Cho phep UPDATE hoa don DA_THANH_TOAN';

    EXCEPTION
        WHEN raise_exception THEN

            IF SQLERRM LIKE 'TEST FAIL BR14:%' THEN
                RAISE;
            END IF;

            IF SQLERRM NOT LIKE 'BR14:%' THEN
                RAISE;
            END IF;

            RAISE NOTICE
                'PASS BR14: Chan UPDATE hoa don DA_THANH_TOAN';
    END;


    --------------------------------------------------------------------------
    -- 21. BR14 - HOA DON DA THANH TOAN KHONG DUOC DELETE
    --------------------------------------------------------------------------

    BEGIN

        DELETE FROM hoa_don
         WHERE hoa_don_id = v_hd_moi_id;

        RAISE EXCEPTION
            'TEST FAIL BR14: Cho phep DELETE hoa don DA_THANH_TOAN';

    EXCEPTION
        WHEN raise_exception THEN

            IF SQLERRM LIKE 'TEST FAIL BR14:%' THEN
                RAISE;
            END IF;

            IF SQLERRM NOT LIKE 'BR14:%' THEN
                RAISE;
            END IF;

            RAISE NOTICE
                'PASS BR14: Chan DELETE hoa don DA_THANH_TOAN';
    END;


    --------------------------------------------------------------------------
    -- 22. HOAN TAT
    --------------------------------------------------------------------------

    RAISE NOTICE
        'HOAN TAT: CAC KIEM THU BR02, BR03, BR07, BR14, BR15 DA PASS.';

END;
$$;

-- ============================================================================
-- ROLLBACK: KHONG DE LAI DU LIEU KIEM THU
-- ============================================================================

ROLLBACK;