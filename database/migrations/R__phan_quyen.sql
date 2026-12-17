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

-- 2. Thu hoi quyen du / quyen mac dinh khong mong muon cua role_admin
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM role_admin;
REVOKE ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public FROM role_admin;
REVOKE ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public FROM role_admin;

-- Quyen schema co ban
GRANT USAGE ON SCHEMA public TO role_admin, role_receptionist, role_doctor, role_pharmacist, role_technician;

-- 3. Quyen cho role_admin: doc/ghi khong DELETE tren bang nghiep vu, chi SELECT tren audit_log
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO role_admin;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO role_admin;
REVOKE DELETE ON ALL TABLES IN SCHEMA public FROM role_admin;

-- Neu co bang audit_log: chi cho phep SELECT (khong INSERT/UPDATE/DELETE)
DO $$
BEGIN
    IF to_regclass('public.audit_log') IS NOT NULL THEN
        REVOKE INSERT, UPDATE, DELETE ON TABLE public.audit_log FROM role_admin;
        GRANT SELECT ON TABLE public.audit_log TO role_admin;
    END IF;
END
$$;

-- 4. Quyen nghiep vu kho cho role_pharmacist (khong DELETE tren bang nghiep vu)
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
END
$$;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO role_pharmacist;

-- 5. Quyen cho bang lich_truc theo ma tran 2.7.2
DO $$
BEGIN
    IF to_regclass('public.lich_truc') IS NOT NULL THEN
        GRANT SELECT ON TABLE public.lich_truc TO role_admin, role_receptionist, role_doctor, role_pharmacist, role_technician;
        GRANT INSERT, UPDATE ON TABLE public.lich_truc TO role_admin;
    END IF;
END
$$;

-- 6. Cap quyen thuc thi ham / thu tuc (sp_ke_don cho role_doctor, fn_lich_su_don cho role_admin)
DO $$
DECLARE
    fn_rec record;
BEGIN
    FOR fn_rec IN
        SELECT p.oid::regprocedure AS sig
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.proname = 'sp_ke_don'
    LOOP
        EXECUTE format('GRANT EXECUTE ON %s TO role_doctor', fn_rec.sig);
    END LOOP;

    FOR fn_rec IN
        SELECT p.oid::regprocedure AS sig
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.proname = 'fn_lich_su_don'
    LOOP
        EXECUTE format('GRANT EXECUTE ON %s TO role_admin', fn_rec.sig);
    END LOOP;
END
$$;