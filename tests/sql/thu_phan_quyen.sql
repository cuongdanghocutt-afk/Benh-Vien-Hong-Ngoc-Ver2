-- =============================================================================
-- thu_phan_quyen.sql - Kiem thu RBAC cho 5 vai tro (Issue #29)
-- Chay: psql -v ON_ERROR_STOP=0 -U postgres -d hospital -f tests/sql/thu_phan_quyen.sql
-- =============================================================================

\set QUIET off

-- 1. role_admin: duoc SELECT tren audit_log, khong duoc DELETE tren bang nghiep vu
RESET ROLE;
SET ROLE role_admin;
SELECT count(*) AS admin_audit_log_rows FROM public.audit_log;
DELETE FROM public.thuoc WHERE 1 = 0; -- Ky vong: permission denied

-- 2. role_receptionist: duoc SELECT lich_truc, khong duoc SELECT chi_tiet_don_thuoc
RESET ROLE;
SET ROLE role_receptionist;
SELECT count(*) AS receptionist_lich_truc_rows FROM public.lich_truc;
SELECT count(*) AS receptionist_ctdt_rows FROM public.chi_tiet_don_thuoc; -- Ky vong: permission denied

-- 3. role_doctor: duoc SELECT thuoc, khong duoc UPDATE audit_log
RESET ROLE;
SET ROLE role_doctor;
SELECT count(*) AS doctor_thuoc_rows FROM public.thuoc;
UPDATE public.audit_log SET hanh_dong = 'UPDATE' WHERE 1 = 0; -- Ky vong: permission denied

-- 4. role_pharmacist: duoc SELECT lo_thuoc, khong duoc DELETE tren bang nghiep vu
RESET ROLE;
SET ROLE role_pharmacist;
SELECT count(*) AS pharmacist_lo_thuoc_rows FROM public.lo_thuoc;
DELETE FROM public.lo_thuoc WHERE 1 = 0; -- Ky vong: permission denied

-- 5. role_technician: duoc SELECT lich_truc, khong duoc INSERT/UPDATE audit_log
RESET ROLE;
SET ROLE role_technician;
SELECT count(*) AS technician_lich_truc_rows FROM public.lich_truc;
INSERT INTO public.audit_log DEFAULT VALUES; -- Ky vong: permission denied

RESET ROLE;