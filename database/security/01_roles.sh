#!/bin/bash
set -e

psql -v ON_ERROR_STOP=1 \
     -v app_user="${APP_DB_USER:-hospital_app_user}" \
     -v app_pass="${APP_DB_PASSWORD}" --username "$POSTGRES_USER" \
     --dbname "$POSTGRES_DB" <<-'EOSQL'
-- 1. Tạo 5 vai trò nhóm quyền (NOLOGIN)
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'role_admin') THEN
        CREATE ROLE role_admin NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'role_receptionist') THEN
        CREATE ROLE role_receptionist NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'role_doctor') THEN
        CREATE ROLE role_doctor NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'role_pharmacist') THEN
        CREATE ROLE role_pharmacist NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'role_technician') THEN
        CREATE ROLE role_technician NOLOGIN;
    END IF;
END
$$;

-- 2. Tạo tài khoản ứng dụng đọc mật khẩu từ biến môi trường
SELECT format(
    'CREATE ROLE %I WITH LOGIN NOSUPERUSER NOINHERIT PASSWORD %L',
    :'app_user',
    :'app_pass'
)
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = :'app_user')
\gexec

-- 3. Cấp tư cách thành viên 5 vai trò cho tài khoản ứng dụng
SELECT format(
    'GRANT role_admin, role_receptionist, role_doctor, role_pharmacist, role_technician TO %I',
    :'app_user'
)
\gexec
EOSQL