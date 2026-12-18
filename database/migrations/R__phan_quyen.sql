-- =============================================================================
-- R__phan_quyen.sql - Cau hinh RBAC theo ma tran 2.7.2 va Issue #29
-- =============================================================================

-- 1. Tao 5 role an toan (idempotent)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'role_admin') THEN
        CREATE ROLE role_admin NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'role_receptionist') THEN
        CREATE ROLE role_receptionist NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'role_doctor') THEN
        CREATE ROLE role_doctor NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'role_pharmacist') THEN
        CREATE ROLE role_pharmacist NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'role_technician') THEN
        CREATE ROLE role_technician NOLOGIN;
    END IF;
END
$$;

-- 2. Thu hoi quyen mac dinh cua PUBLIC
REVOKE ALL ON SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;

-- Quyen schema co ban
GRANT USAGE ON SCHEMA public TO role_admin, role_receptionist, role_doctor, role_pharmacist, role_technician;

-- Thu hoi DELETE tren bang nghiep vu cho cac role
REVOKE DELETE ON ALL TABLES IN SCHEMA public FROM role_admin, role_receptionist, role_doctor, role_pharmacist, role_technician;

-- 3. Quyen cho role_admin (khong dung ALL TABLES mu; chi ro cac bang co mat)
DO $$
DECLARE
    tbl text;
    admin_tables text[] := ARRAY[
        'benh_nhan',
        'lich_kham',
        'ho_so_kham',
        'don_thuoc',
        'chi_tiet_don_thuoc',
        'thuoc',
        'lo_thuoc',
        'phieu_nhap_kho',
        'chi_tiet_phieu_nhap',
        'nha_cung_cap',
        'phieu_xuat_kho',
        'chi_tiet_phieu_xuat',
        'chi_tiet_xuat_lo',
        'lich_truc',
        'nhan_vien',
        'khoa_phong'
    ];
BEGIN
    FOREACH tbl IN ARRAY admin_tables LOOP
        IF to_regclass(format('public.%I', tbl)) IS NOT NULL THEN
            EXECUTE format('GRANT SELECT, INSERT, UPDATE ON TABLE public.%I TO role_admin', tbl);
        END IF;
    END LOOP;
END
$$;

-- audit_log: role_admin chi duoc SELECT
DO $$
BEGIN
    IF to_regclass('public.audit_log') IS NOT NULL THEN
        REVOKE INSERT, UPDATE, DELETE ON TABLE public.audit_log FROM role_admin, role_receptionist, role_doctor, role_pharmacist, role_technician;
        GRANT SELECT ON TABLE public.audit_log TO role_admin;
    END IF;
END
$$;

-- 4. Quyen nghiep vu cho role_receptionist
DO $$
DECLARE
    tbl text;
    reception_tables text[] := ARRAY[
        'benh_nhan',
        'lich_kham',
        'lich_truc'
    ];
BEGIN
    FOREACH tbl IN ARRAY reception_tables LOOP
        IF to_regclass(format('public.%I', tbl)) IS NOT NULL THEN
            EXECUTE format('GRANT SELECT, INSERT, UPDATE ON TABLE public.%I TO role_receptionist', tbl);
        END IF;
    END LOOP;
END
$$;

-- 5. Quyen nghiep vu cho role_doctor
DO $$
DECLARE
    tbl text;
    doctor_read_tables text[] := ARRAY[
        'benh_nhan',
        'lich_kham',
        'thuoc',
        'lich_truc'
    ];
    doctor_write_tables text[] := ARRAY[
        'ho_so_kham',
        'don_thuoc',
        'chi_tiet_don_thuoc'
    ];
BEGIN
    FOREACH tbl IN ARRAY doctor_read_tables LOOP
        IF to_regclass(format('public.%I', tbl)) IS NOT NULL THEN
            EXECUTE format('GRANT SELECT ON TABLE public.%I TO role_doctor', tbl);
        END IF;
    END LOOP;

    FOREACH tbl IN ARRAY doctor_write_tables LOOP
        IF to_regclass(format('public.%I', tbl)) IS NOT NULL THEN
            EXECUTE format('GRANT SELECT, INSERT, UPDATE ON TABLE public.%I TO role_doctor', tbl);
        END IF;
    END LOOP;
END
$$;

-- 6. Quyen nghiep vu kho cho role_pharmacist
DO $$
DECLARE
    tbl text;
    kho_tables text[] := ARRAY[
        'thuoc',
        'lo_thuoc',
        'phieu_nhap_kho',
        'chi_tiet_phieu_nhap',
        'nha_cung_cap',
        'phieu_xuat_kho',
        'chi_tiet_phieu_xuat',
        'chi_tiet_xuat_lo',
        'don_thuoc',
        'chi_tiet_don_thuoc'
    ];
BEGIN
    FOREACH tbl IN ARRAY kho_tables LOOP
        IF to_regclass(format('public.%I', tbl)) IS NOT NULL THEN
            EXECUTE format('GRANT SELECT, INSERT, UPDATE ON TABLE public.%I TO role_pharmacist', tbl);
        END IF;
    END LOOP;

    IF to_regclass('public.lich_truc') IS NOT NULL THEN
        GRANT SELECT ON TABLE public.lich_truc TO role_pharmacist;
    END IF;
END
$$;

-- 7. Quyen nghiep vu cho role_technician
DO $$
BEGIN
    IF to_regclass('public.lich_truc') IS NOT NULL THEN
        GRANT SELECT ON TABLE public.lich_truc TO role_technician;
    END IF;
    IF to_regclass('public.benh_nhan') IS NOT NULL THEN
        GRANT SELECT ON TABLE public.benh_nhan TO role_technician;
    END IF;
END
$$;

-- 8. Sequence USAGE/SELECT cho cac role co INSERT
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO role_admin, role_receptionist, role_doctor, role_pharmacist;

-- 9. Cap quyen thuc thi ham / thu tuc
-- Thay cho khối vòng lặp ở mục 9
DO $$
DECLARE
    fn_rec record;
    obj_kind text;
BEGIN
    FOR fn_rec IN
        SELECT p.oid::regprocedure AS sig, p.prokind
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.proname IN ('sp_ke_don', 'fn_lich_su_don')
          AND p.prokind IN ('f', 'p')
    LOOP
        obj_kind := CASE WHEN fn_rec.prokind = 'p' THEN 'PROCEDURE' ELSE 'FUNCTION' END;
        IF pg_get_function_identity_arguments(fn_rec.sig) IS NOT NULL THEN
            IF split_part(fn_rec.sig::text, '(', 1) = 'sp_ke_don' THEN
                EXECUTE format('GRANT EXECUTE ON %s %s TO role_doctor', obj_kind, fn_rec.sig);
            ELSE
                EXECUTE format('GRANT EXECUTE ON %s %s TO role_admin', obj_kind, fn_rec.sig);
            END IF;
        END IF;
    END LOOP;
END
$$;