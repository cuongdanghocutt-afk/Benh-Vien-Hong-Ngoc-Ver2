# TỪ ĐIỂN DỮ LIỆU – HỆ THỐNG QUẢN LÝ BỆNH VIỆN

**Nền tảng CSDL:** PostgreSQL (cú pháp DDL đối chiếu theo migration được cung cấp).  
**Phạm vi:** 21 bảng, toàn bộ cột, 32 khóa ngoại và cấu trúc dữ liệu kiểm toán JSONB.  
**Nguồn đối chiếu:** V1\_\_init_schema(6).sql.

## 1. Mục đích và quy ước

Từ điển dữ liệu mô tả ý nghĩa nghiệp vụ, kiểu dữ liệu, ràng buộc và ví dụ của từng thuộc tính trong lược đồ. Đây là tài liệu tra cứu thống nhất giữa nhóm phát triển, người kiểm thử và người bảo trì; không thay thế DDL/Flyway.

- BIGSERIAL: cột số nguyên 64-bit có sequence tự sinh; trong PostgreSQL tương đương BIGINT kèm mặc định lấy giá trị từ sequence. Vì vậy cột BIGSERIAL là khóa tự tăng khi được khai báo PRIMARY KEY trong migration này.

- BIGINT, INT: số nguyên; VARCHAR(n): chuỗi tối đa n ký tự; TEXT: văn bản dài; NUMERIC(p,s): số thập phân chính xác; DATE: ngày; TIMESTAMPTZ: thời điểm có múi giờ; BOOLEAN: đúng/sai; JSONB: dữ liệu JSON dạng nhị phân có thể truy vấn.

- PK: khóa chính; FK: khóa ngoại; UNIQUE: duy nhất; NOT NULL: bắt buộc; CHECK: điều kiện hợp lệ; DEFAULT: giá trị mặc định.

- Nếu cột không có NOT NULL, cột có thể nhận NULL theo DDL hiện tại. UNIQUE trong PostgreSQL vẫn cho phép nhiều giá trị NULL (trừ khi có quy định khác).

## 2. Đặc tả chi tiết 21 bảng

### 2.1. Bảng khoa_phong

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| khoa_phong_id | BIGSERIAL | PK | Mã định danh duy nhất của khoa/phòng. | 101 |
| ma_khoa | VARCHAR(20) | UNIQUE; NOT NULL | Mã nghiệp vụ của khoa/phòng. | KHOA_NOI |
| ten_khoa | VARCHAR(120) | NOT NULL | Tên hiển thị của khoa/phòng. | Khoa Nội tổng hợp |
| loai_khoa | VARCHAR(30) | NOT NULL; CHECK (loai_khoa IN ('KHOA_LAM_SANG', 'CAN_LAM_SANG', 'DUOC', 'HANH_CHINH', 'QUAN_TRI')) | Phân loại khoa/phòng theo nhóm chức năng. | KHOA_LAM_SANG |
| parent_id | BIGINT | FK | Mã định danh khoa/phòng cha trong cấu trúc phân cấp; NULL nếu là nút gốc. | 101 |
| is_active | BOOLEAN | NOT NULL; DEFAULT TRUE | Trạng thái hoạt động của bản ghi; FALSE thường dùng để ngừng sử dụng mà không xóa lịch sử. | TRUE |

**Ràng buộc cấp bảng:**

- CHECK (parent_id IS NULL OR parent_id \<\> khoa_phong_id)

### 2.2. Bảng vai_tro

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| vai_tro_id | BIGSERIAL | PK | Mã định danh vai trò. | 101 |
| ma_vai_tro | VARCHAR(30) | UNIQUE; NOT NULL | Mã nghiệp vụ duy nhất của vai trò người dùng. | BAC_SI |
| ten_vai_tro | VARCHAR(80) | NOT NULL | Tên mô tả vai trò. | Bác sĩ |
| db_role_name | VARCHAR(63) | UNIQUE; NOT NULL | Tên vai trò tương ứng ở tầng PostgreSQL. | role_doctor |

### 2.3. Bảng nhan_vien

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| nhan_vien_id | BIGSERIAL | PK | Mã định danh nhân viên. | 101 |
| ma_nhan_vien | VARCHAR(20) | UNIQUE; NOT NULL | Mã nhân viên dùng trong nghiệp vụ. | NV001 |
| ho_ten | VARCHAR(120) | NOT NULL | Họ và tên đầy đủ. | Nguyễn Văn Minh |
| so_dien_thoai | VARCHAR(15) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Số điện thoại liên hệ. | 0901234567 |
| email | VARCHAR(120) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Địa chỉ thư điện tử liên hệ. | <bacsi@example.com> |
| chuc_danh | VARCHAR(50) | NOT NULL | Chức danh hoặc vị trí công tác. | Bác sĩ Nội tổng hợp |
| khoa_phong_id | BIGINT | FK; NOT NULL | Mã định danh duy nhất của khoa/phòng. | 101 |
| is_active | BOOLEAN | NOT NULL; DEFAULT TRUE | Trạng thái hoạt động của bản ghi; FALSE thường dùng để ngừng sử dụng mà không xóa lịch sử. | TRUE |

### 2.4. Bảng tai_khoan

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| tai_khoan_id | BIGSERIAL | PK | Mã định danh tài khoản đăng nhập. | 101 |
| nhan_vien_id | BIGINT | FK; UNIQUE; NOT NULL | Mã định danh nhân viên. | 101 |
| vai_tro_id | BIGINT | FK; NOT NULL | Mã định danh vai trò. | 101 |
| ten_dang_nhap | VARCHAR(60) | UNIQUE; NOT NULL | Tên đăng nhập duy nhất của tài khoản. | bs.nguyenvana |
| mat_khau_hash | VARCHAR(255) | NOT NULL | Chuỗi băm mật khẩu; lưu giá trị băm, không lưu mật khẩu thuần. | \$2b\$12\$KIXQv8b0q8Yk2wYz8nq7uOQvWqJ3yN5J2YgV9x1x0a2b3c4d5e6fG |
| is_active | BOOLEAN | NOT NULL; DEFAULT TRUE | Trạng thái hoạt động của bản ghi; FALSE thường dùng để ngừng sử dụng mà không xóa lịch sử. | TRUE |
| ngay_tao | TIMESTAMPTZ | NOT NULL; DEFAULT NOW() | Thời điểm tạo bản ghi. | 2026-12-07 08:30:00+07 |

### 2.5. Bảng benh_nhan

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| benh_nhan_id | BIGSERIAL | PK | Mã định danh bệnh nhân. | 101 |
| ma_benh_nhan | VARCHAR(20) | UNIQUE; NOT NULL | Mã hồ sơ bệnh nhân dùng trong nghiệp vụ. | BN001 |
| ho_ten | VARCHAR(120) | NOT NULL | Họ và tên đầy đủ. | Nguyễn Văn Minh |
| ngay_sinh | DATE | NOT NULL | Ngày sinh của bệnh nhân. | 2026-12-07 |
| gioi_tinh | VARCHAR(10) | NOT NULL; CHECK (gioi_tinh IN ('NAM', 'NU', 'KHAC')) | Giới tính theo tập giá trị được hệ thống quy định. | NAM |
| cccd | VARCHAR(12) | UNIQUE; CHECK (cccd IS NULL OR cccd ~ '^\[0-9\]{12}\$') | Số căn cước công dân; có thể để trống nếu chưa cung cấp. | 012345678901 |
| so_dien_thoai | VARCHAR(15) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Số điện thoại liên hệ. | 0901234567 |
| dia_chi | VARCHAR(255) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Địa chỉ liên hệ hoặc nơi cư trú. | Số 12, phố Trần Phú, quận Hà Đông, Hà Nội |
| ngay_tao | TIMESTAMPTZ | NOT NULL; DEFAULT NOW() | Thời điểm tạo bản ghi. | 2026-12-07 08:30:00+07 |

### 2.6. Bảng the_bhyt

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| the_bhyt_id | BIGSERIAL | PK | Mã định danh thẻ bảo hiểm y tế. | 101 |
| benh_nhan_id | BIGINT | FK; NOT NULL | Mã định danh bệnh nhân. | 101 |
| ma_bhyt | VARCHAR(15) | UNIQUE; NOT NULL; CHECK (ma_bhyt ~ '^\[A-Z\]{2}\[0-9\]{13}\$') | Mã số thẻ bảo hiểm y tế. | AB1234567890123 |
| muc_huong | NUMERIC(5,2) | NOT NULL; CHECK (muc_huong \>= 0 AND muc_huong \<= 100) | Tỷ lệ phần trăm quyền lợi bảo hiểm được hưởng. | 80.00 |
| tu_ngay | DATE | NOT NULL | Ngày bắt đầu hiệu lực thẻ. | 2026-12-07 |
| den_ngay | DATE | NOT NULL | Ngày kết thúc hiệu lực thẻ. | 2026-12-07 |
| is_active | BOOLEAN | NOT NULL; DEFAULT TRUE | Trạng thái hoạt động của bản ghi; FALSE thường dùng để ngừng sử dụng mà không xóa lịch sử. | TRUE |

**Ràng buộc cấp bảng:**

- CHECK (den_ngay \>= tu_ngay)

### 2.7. Bảng lich_truc

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| lich_truc_id | BIGSERIAL | PK | Mã định danh lịch trực. | 101 |
| nhan_vien_id | BIGINT | FK; NOT NULL; UNIQUE theo (nhan_vien_id, ngay_truc, ca_truc) | Mã định danh nhân viên. | 101 |
| khoa_phong_id | BIGINT | FK; NOT NULL | Mã định danh duy nhất của khoa/phòng. | 101 |
| ngay_truc | DATE | NOT NULL; UNIQUE theo (nhan_vien_id, ngay_truc, ca_truc) | Ngày nhân viên thực hiện ca trực. | 2026-12-07 |
| ca_truc | VARCHAR(20) | NOT NULL; CHECK (ca_truc IN ('SANG', 'CHIEU', 'TOI')); UNIQUE theo (nhan_vien_id, ngay_truc, ca_truc) | Buổi trực: sáng, chiều hoặc tối. | SANG |
| phong_kham | VARCHAR(50) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Phòng khám được phân công trong ca trực. | Phòng khám Nội 01 |

**Ràng buộc cấp bảng:**

- UNIQUE (nhan_vien_id, ngay_truc, ca_truc)

### 2.8. Bảng lich_hen

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| lich_hen_id | BIGSERIAL | PK | Mã định danh lịch hẹn. | 101 |
| benh_nhan_id | BIGINT | FK; NOT NULL | Mã định danh bệnh nhân. | 101 |
| bac_si_id | BIGINT | FK; NOT NULL | Mã nhân viên đảm nhiệm vai trò bác sĩ. | 101 |
| khoa_phong_id | BIGINT | FK; NOT NULL | Mã định danh duy nhất của khoa/phòng. | 101 |
| ngay_kham | DATE | NOT NULL | Ngày dự kiến khám. | 2026-12-07 |
| ca_kham | VARCHAR(20) | NOT NULL; CHECK (ca_kham IN ('SANG', 'CHIEU', 'TOI')) | Buổi khám: sáng, chiều hoặc tối. | CHIEU |
| so_thu_tu | INT | NOT NULL; CHECK (so_thu_tu \> 0) | Số thứ tự của lượt khám trong khung lịch. | 1 |
| trang_thai | VARCHAR(20) | NOT NULL; DEFAULT 'CHO_KHAM'; CHECK (trang_thai IN ('CHO_KHAM', 'DANG_KHAM', 'HOAN_THANH', 'DA_HUY')) | Trạng thái xử lý hiện tại của đối tượng nghiệp vụ. | CHO_KHAM |
| ly_do_huy | VARCHAR(255) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Lý do hủy nghiệp vụ; NULL khi không bị hủy hoặc chưa ghi nhận lý do. | Bệnh nhân đề nghị hủy lịch hẹn |

**Chỉ mục duy nhất có điều kiện BR01:** uq_lich_hen_bac_si_khung_gio trên (bac_si_id, ngay_kham, ca_kham, so_thu_tu) chỉ áp dụng khi trang_thai \<\> 'DA_HUY'. Vì vậy lịch đã hủy không chiếm khung giờ; không được diễn giải đây là UNIQUE toàn phần.

### 2.9. Bảng ca_kham

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| ca_kham_id | BIGSERIAL | PK | Mã định danh ca khám. | 101 |
| ma_ca_kham | VARCHAR(25) | UNIQUE; NOT NULL | Mã nghiệp vụ duy nhất của ca khám. | CK20261207001 |
| benh_nhan_id | BIGINT | FK; NOT NULL | Mã định danh bệnh nhân. | 101 |
| bac_si_id | BIGINT | FK; NOT NULL | Mã nhân viên đảm nhiệm vai trò bác sĩ. | 101 |
| khoa_phong_id | BIGINT | FK; NOT NULL | Mã định danh duy nhất của khoa/phòng. | 101 |
| lich_hen_id | BIGINT | FK; UNIQUE | Mã định danh lịch hẹn. | 101 |
| thoi_gian_kham | TIMESTAMPTZ | NOT NULL; DEFAULT NOW() | Thời điểm diễn ra ca khám. | 2026-12-07 08:30:00+07 |
| trieu_chung | TEXT | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Thông tin triệu chứng do bệnh nhân cung cấp hoặc được ghi nhận. | Nội dung ví dụ |
| chan_doan | TEXT | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Nội dung chẩn đoán của bác sĩ. | Nội dung ví dụ |
| huong_dieu_tri | TEXT | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Hướng xử trí hoặc điều trị được đề xuất. | Nội dung ví dụ |
| tien_kham | NUMERIC(12,2) | NOT NULL; DEFAULT 0; CHECK (tien_kham \>= 0) | Chi phí khám, tính bằng đơn vị tiền tệ của hệ thống. | 100000.00 |
| trang_thai | VARCHAR(20) | NOT NULL; DEFAULT 'CHO_KHAM'; CHECK (trang_thai IN ('CHO_KHAM', 'DANG_KHAM', 'HOAN_THANH', 'DA_HUY')) | Trạng thái xử lý hiện tại của đối tượng nghiệp vụ. | CHO_KHAM |
| ly_do_huy | VARCHAR(255) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Lý do hủy nghiệp vụ; NULL khi không bị hủy hoặc chưa ghi nhận lý do. | Bác sĩ hủy ca khám theo yêu cầu của bệnh nhân |

### 2.10. Bảng dich_vu_cls

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| dich_vu_cls_id | BIGSERIAL | PK | Mã định danh dịch vụ cận lâm sàng. | 101 |
| ma_dich_vu | VARCHAR(20) | UNIQUE; NOT NULL | Mã nghiệp vụ duy nhất của dịch vụ. | DV001 |
| ten_dich_vu | VARCHAR(150) | NOT NULL | Tên dịch vụ cận lâm sàng. | Xét nghiệm công thức máu |
| loai_dich_vu | VARCHAR(30) | NOT NULL; CHECK (loai_dich_vu IN ('XET_NGHIEM', 'CHAN_DOAN_HINH_ANH', 'THAM_DO_CHUC_NANG')) | Nhóm dịch vụ: xét nghiệm, chẩn đoán hình ảnh hoặc thăm dò chức năng. | XET_NGHIEM |
| don_gia | NUMERIC(12,2) | NOT NULL; CHECK (don_gia \>= 0) | Đơn giá áp dụng; ở bảng chi tiết là giá được chụp tại thời điểm chỉ định/ghi nhận. | 100000.00 |
| thuoc_bhyt | BOOLEAN | NOT NULL; DEFAULT FALSE | Cho biết dịch vụ/thuốc có thuộc phạm vi bảo hiểm y tế hay không. | TRUE |
| is_active | BOOLEAN | NOT NULL; DEFAULT TRUE | Trạng thái hoạt động của bản ghi; FALSE thường dùng để ngừng sử dụng mà không xóa lịch sử. | TRUE |

### 2.11. Bảng chi_tiet_chi_dinh

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| chi_tiet_cd_id | BIGSERIAL | PK | Mã định danh dòng chi tiết chỉ định. | 101 |
| ca_kham_id | BIGINT | FK; NOT NULL; UNIQUE theo (ca_kham_id, dich_vu_cls_id) | Mã định danh ca khám. | 101 |
| dich_vu_cls_id | BIGINT | FK; NOT NULL; UNIQUE theo (ca_kham_id, dich_vu_cls_id) | Mã định danh dịch vụ cận lâm sàng. | 101 |
| ktv_id | BIGINT | FK | Mã nhân viên kỹ thuật viên thực hiện; có thể NULL khi chưa phân công. | 101 |
| so_luong | INT | NOT NULL; DEFAULT 1; CHECK (so_luong \> 0) | Số lượng dịch vụ hoặc thuốc. | 1 |
| don_gia | NUMERIC(12,2) | NOT NULL; CHECK (don_gia \>= 0) | Đơn giá áp dụng; ở bảng chi tiết là giá được chụp tại thời điểm chỉ định/ghi nhận. | 100000.00 |
| ket_qua | TEXT | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Kết quả thực hiện dịch vụ cận lâm sàng. | Nội dung ví dụ |
| ket_luan | TEXT | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Kết luận chuyên môn từ kết quả cận lâm sàng. | Nội dung ví dụ |
| trang_thai | VARCHAR(20) | NOT NULL; DEFAULT 'CHO_THUC_HIEN'; CHECK (trang_thai IN ('CHO_THUC_HIEN', 'DANG_THUC_HIEN', 'CO_KET_QUA', 'DA_HUY')) | Trạng thái xử lý hiện tại của đối tượng nghiệp vụ. | CHO_KHAM |
| ly_do_huy | VARCHAR(255) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Lý do hủy nghiệp vụ; NULL khi không bị hủy hoặc chưa ghi nhận lý do. | Bác sĩ hủy chỉ định do chọn nhầm dịch vụ |

**Ràng buộc cấp bảng:**

- UNIQUE (ca_kham_id, dich_vu_cls_id)

### 2.12. Bảng nha_cung_cap

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| nha_cung_cap_id | BIGSERIAL | PK | Mã định danh nhà cung cấp. | 101 |
| ma_ncc | VARCHAR(20) | UNIQUE; NOT NULL | Mã nghiệp vụ của nhà cung cấp. | NCC001 |
| ten_ncc | VARCHAR(150) | NOT NULL | Tên nhà cung cấp dược phẩm. | Công ty Dược phẩm An Khang |
| so_dien_thoai | VARCHAR(15) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Số điện thoại liên hệ. | 0901234567 |
| dia_chi | VARCHAR(255) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Địa chỉ liên hệ hoặc nơi cư trú. | Số 12, phố Trần Phú, quận Hà Đông, Hà Nội |
| is_active | BOOLEAN | NOT NULL; DEFAULT TRUE | Trạng thái hoạt động của bản ghi; FALSE thường dùng để ngừng sử dụng mà không xóa lịch sử. | TRUE |

### 2.13. Bảng thuoc

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| thuoc_id | BIGSERIAL | PK | Mã định danh thuốc. | 101 |
| ma_thuoc | VARCHAR(20) | UNIQUE; NOT NULL | Mã nghiệp vụ duy nhất của thuốc. | T001 |
| ten_thuoc | VARCHAR(150) | NOT NULL | Tên thuốc. | Paracetamol 500 mg |
| hoat_chat | VARCHAR(150) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Tên hoạt chất chính của thuốc. | Paracetamol |
| don_vi_tinh | VARCHAR(30) | NOT NULL | Đơn vị tính của thuốc. | Viên |
| gia_ban | NUMERIC(12,2) | NOT NULL; CHECK (gia_ban \>= 0) | Giá bán niêm yết của thuốc. | 100000.00 |
| nguong_canh_bao | INT | NOT NULL; DEFAULT 0; CHECK (nguong_canh_bao \>= 0) | Ngưỡng tồn kho dùng để cảnh báo khi số lượng tồn thấp. | 1 |
| thuoc_bhyt | BOOLEAN | NOT NULL; DEFAULT FALSE | Cho biết dịch vụ/thuốc có thuộc phạm vi bảo hiểm y tế hay không. | TRUE |
| is_active | BOOLEAN | NOT NULL; DEFAULT TRUE | Trạng thái hoạt động của bản ghi; FALSE thường dùng để ngừng sử dụng mà không xóa lịch sử. | TRUE |

### 2.14. Bảng phieu_nhap_kho

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| phieu_nhap_id | BIGSERIAL | PK | Mã định danh phiếu nhập kho. | 101 |
| ma_phieu_nhap | VARCHAR(25) | UNIQUE; NOT NULL | Mã nghiệp vụ duy nhất của phiếu nhập. | PN001 |
| nha_cung_cap_id | BIGINT | FK; NOT NULL | Mã định danh nhà cung cấp. | 101 |
| nguoi_nhap_id | BIGINT | FK; NOT NULL | Mã nhân viên thực hiện nhập kho. | 101 |
| ngay_nhap | TIMESTAMPTZ | NOT NULL; DEFAULT NOW() | Thời điểm lập/ghi nhận phiếu nhập. | 2026-12-07 08:30:00+07 |
| ghi_chu | TEXT | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Thông tin ghi chú bổ sung. | Nội dung ví dụ |

### 2.15. Bảng lo_thuoc

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| lo_thuoc_id | BIGSERIAL | PK | Mã định danh lô thuốc. | 101 |
| thuoc_id | BIGINT | FK; NOT NULL; UNIQUE theo (thuoc_id, so_lo) | Mã định danh thuốc. | 101 |
| so_lo | VARCHAR(50) | NOT NULL; UNIQUE theo (thuoc_id, so_lo) | Số/ký hiệu lô do nhà sản xuất hoặc đơn vị cung ứng cấp. | LOT-2026-001 |
| ngay_san_xuat | DATE | NOT NULL | Ngày sản xuất của lô thuốc. | 2026-12-07 |
| han_su_dung | DATE | NOT NULL | Ngày hết hạn sử dụng của lô thuốc. | 2026-12-07 |
| so_luong_ton | INT | NOT NULL; DEFAULT 0; CHECK (so_luong_ton \>= 0) | Số lượng hiện còn trong kho của lô thuốc. | 1 |

**Ràng buộc cấp bảng:**

- UNIQUE (thuoc_id, so_lo)

- CHECK (han_su_dung \> ngay_san_xuat)

### 2.16. Bảng don_thuoc

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| don_thuoc_id | BIGSERIAL | PK | Mã định danh đơn thuốc. | 101 |
| ma_don_thuoc | VARCHAR(25) | UNIQUE; NOT NULL | Mã nghiệp vụ duy nhất của đơn thuốc. | DT001 |
| ca_kham_id | BIGINT | FK; NOT NULL | Mã định danh ca khám. | 101 |
| bac_si_id | BIGINT | FK; NOT NULL | Mã nhân viên đảm nhiệm vai trò bác sĩ. | 101 |
| duoc_si_xuat_id | BIGINT | FK | Mã nhân viên dược sĩ thực hiện xuất thuốc; NULL khi chưa xuất. | 101 |
| ngay_ke | TIMESTAMPTZ | NOT NULL; DEFAULT NOW() | Thời điểm bác sĩ kê đơn. | 2026-12-07 08:30:00+07 |
| thoi_gian_xuat | TIMESTAMPTZ | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Thời điểm đơn thuốc được xuất. | 2026-12-07 08:30:00+07 |
| loi_dan | TEXT | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Lời dặn hoặc hướng dẫn chung của bác sĩ. | Nội dung ví dụ |
| trang_thai | VARCHAR(20) | NOT NULL; DEFAULT 'CHO_XUAT'; CHECK (trang_thai IN ('CHO_XUAT', 'DA_XUAT', 'DA_HUY')) | Trạng thái xử lý hiện tại của đối tượng nghiệp vụ. | CHO_KHAM |
| ly_do_huy | VARCHAR(255) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Lý do hủy nghiệp vụ; NULL khi không bị hủy hoặc chưa ghi nhận lý do. | Bác sĩ hủy đơn do điều chỉnh phác đồ điều trị |

### 2.17. Bảng chi_tiet_don_thuoc

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| chi_tiet_dt_id | BIGSERIAL | PK | Mã định danh dòng chi tiết đơn thuốc. | 101 |
| don_thuoc_id | BIGINT | FK; NOT NULL; UNIQUE theo (don_thuoc_id, thuoc_id) | Mã định danh đơn thuốc. | 101 |
| thuoc_id | BIGINT | FK; NOT NULL; UNIQUE theo (don_thuoc_id, thuoc_id) | Mã định danh thuốc. | 101 |
| so_luong | INT | NOT NULL; CHECK (so_luong \> 0) | Số lượng dịch vụ hoặc thuốc. | 1 |
| don_gia | NUMERIC(12,2) | NOT NULL; CHECK (don_gia \>= 0) | Đơn giá áp dụng; ở bảng chi tiết là giá được chụp tại thời điểm chỉ định/ghi nhận. | 100000.00 |
| lieu_dung | VARCHAR(120) | NOT NULL | Liều dùng được kê cho thuốc. | 1 viên/lần, ngày 3 lần |
| so_ngay_dung | INT | NOT NULL; CHECK (so_ngay_dung \> 0) | Số ngày sử dụng thuốc theo đơn. | 1 |
| cach_dung | VARCHAR(120) | NOT NULL | Cách thức/đường dùng hoặc hướng dẫn sử dụng. | Uống sau ăn 30 phút với nước lọc |

**Ràng buộc cấp bảng:**

- UNIQUE (don_thuoc_id, thuoc_id)

### 2.18. Bảng chi_tiet_xuat_lo

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| chi_tiet_xl_id | BIGSERIAL | PK | Mã định danh dòng xuất kho theo lô. | 101 |
| chi_tiet_dt_id | BIGINT | FK; NOT NULL; UNIQUE theo (chi_tiet_dt_id, lo_thuoc_id) | Mã định danh dòng chi tiết đơn thuốc. | 101 |
| lo_thuoc_id | BIGINT | FK; NOT NULL; UNIQUE theo (chi_tiet_dt_id, lo_thuoc_id) | Mã định danh lô thuốc. | 101 |
| so_luong_xuat | INT | NOT NULL; CHECK (so_luong_xuat \> 0) | Số lượng thuốc thực tế xuất từ lô tương ứng. | 1 |

**Ràng buộc cấp bảng:**

- UNIQUE (chi_tiet_dt_id, lo_thuoc_id)

### 2.19. Bảng hoa_don

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| hoa_don_id | BIGSERIAL | PK | Mã định danh hóa đơn viện phí. | 101 |
| ma_hoa_don | VARCHAR(25) | UNIQUE; NOT NULL | Mã nghiệp vụ duy nhất của hóa đơn. | HD001 |
| ca_kham_id | BIGINT | FK; NOT NULL | Mã định danh ca khám. | 101 |
| thu_ngan_id | BIGINT | FK | Mã nhân viên thu ngân lập/ghi nhận thanh toán; có thể NULL. | 101 |
| tien_kham | NUMERIC(12,2) | NOT NULL; DEFAULT 0; CHECK (tien_kham \>= 0) | Chi phí khám, tính bằng đơn vị tiền tệ của hệ thống. | 100000.00 |
| tien_cls | NUMERIC(12,2) | NOT NULL; DEFAULT 0; CHECK (tien_cls \>= 0) | Tổng tiền dịch vụ cận lâm sàng trên hóa đơn. | 100000.00 |
| tien_thuoc | NUMERIC(12,2) | NOT NULL; DEFAULT 0; CHECK (tien_thuoc \>= 0) | Tổng tiền thuốc trên hóa đơn. | 100000.00 |
| bhyt_chi_tra | NUMERIC(12,2) | NOT NULL; DEFAULT 0; CHECK (bhyt_chi_tra \>= 0) | Số tiền bảo hiểm y tế chi trả. | 100000.00 |
| tong_tien | NUMERIC(12,2) | NOT NULL; CHECK (tong_tien \>= 0) | Số tiền người bệnh phải thanh toán sau khi trừ phần BHYT chi trả. | 100000.00 |
| trang_thai | VARCHAR(20) | NOT NULL; DEFAULT 'CHO_THANH_TOAN'; CHECK (trang_thai IN ('CHO_THANH_TOAN', 'DA_THANH_TOAN', 'DA_HUY')) | Trạng thái xử lý hiện tại của đối tượng nghiệp vụ. | CHO_KHAM |
| ngay_lap | TIMESTAMPTZ | NOT NULL; DEFAULT NOW() | Thời điểm lập hóa đơn. | 2026-12-07 08:30:00+07 |
| ngay_thanh_toan | TIMESTAMPTZ | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Thời điểm hóa đơn được thanh toán; NULL nếu chưa thanh toán. | 2026-12-07 08:30:00+07 |
| ly_do_huy | VARCHAR(255) | Không khai báo ràng buộc cột riêng (cho phép NULL nếu không có NOT NULL). | Lý do hủy nghiệp vụ; NULL khi không bị hủy hoặc chưa ghi nhận lý do. | Nhân viên lập nhầm hóa đơn |

**Ràng buộc cấp bảng:**

- CHECK (tong_tien = tien_kham + tien_cls + tien_thuoc - bhyt_chi_tra)

**Chỉ mục duy nhất có điều kiện BR14:** uq_hoa_don_ca_kham_hieu_luc trên (ca_kham_id) chỉ áp dụng khi trang_thai \<\> 'DA_HUY', bảo đảm mỗi ca khám có tối đa một hóa đơn còn hiệu lực.

### 2.20. Bảng audit_log

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| audit_log_id | BIGSERIAL | PK | Mã định danh bản ghi nhật ký kiểm toán. | 101 |
| ten_bang | VARCHAR(63) | NOT NULL | Tên bảng dữ liệu phát sinh sự kiện được ghi nhận. | don_thuoc |
| ban_ghi_id | VARCHAR(64) | NOT NULL | Định danh bản ghi bị tác động, lưu dạng chuỗi để hỗ trợ nhiều kiểu khóa. | 101 |
| hanh_dong | VARCHAR(20) | NOT NULL; CHECK (hanh_dong IN ('INSERT', 'UPDATE', 'DELETE')) | Loại thao tác dữ liệu được kiểm toán: INSERT, UPDATE hoặc DELETE. | INSERT |
| nguoi_thuc_hien | BIGINT | FK | Tài khoản thực hiện thao tác; NULL nếu thao tác không gắn với tài khoản. | 101 |
| thoi_diem | TIMESTAMPTZ | NOT NULL; DEFAULT NOW() | Thời điểm phát sinh sự kiện kiểm toán. | 2026-12-07 08:30:00+07 |
| data_changes | JSONB | NOT NULL | Lưu toàn bộ dòng trước/sau thao tác và bản đồ các cột thực sự thay đổi theo quy ước BR06. | {"old": {"trang_thai": "CHO_XUAT"}, "new": {"trang_thai": "DA_XUAT"}, "changed": {"trang_thai": {"old": "CHO_XUAT", "new": "DA_XUAT"}}} |

### 2.21. Bảng chi_tiet_phieu_nhap

| **Cột** | **Kiểu dữ liệu** | **Ràng buộc** | **Ý nghĩa** | **Ví dụ** |
|---------|------------------|---------------|-------------|-----------|
| chi_tiet_phieu_nhap_id | BIGSERIAL | PK | Mã định danh dòng chi tiết phiếu nhập. | 101 |
| phieu_nhap_id | BIGINT | FK → phieu_nhap_kho(phieu_nhap_id); NOT NULL; UNIQUE theo (phieu_nhap_id, lo_thuoc_id) | Mã định danh phiếu nhập kho. | 101 |
| lo_thuoc_id | BIGINT | FK → lo_thuoc(lo_thuoc_id); NOT NULL; UNIQUE theo (phieu_nhap_id, lo_thuoc_id) | Mã định danh lô thuốc. | 101 |
| so_luong_nhap | INT | NOT NULL | Số lượng thuốc nhập của lô trong phiếu. | 1 |
| gia_nhap | NUMERIC(12,2) | NOT NULL | Đơn giá nhập của lô thuốc tại thời điểm nhập. | 100000.00 |

**Ràng buộc cấp bảng:**

- CHECK (so_luong_nhap \> 0)

- CHECK (gia_nhap \>= 0)

- UNIQUE (phieu_nhap_id, lo_thuoc_id)

## 3. Danh mục 32 khóa ngoại

Tất cả 32 khóa ngoại trong DDL đều khai báo ON DELETE RESTRICT. Không khóa ngoại nào khai báo ON UPDATE; PostgreSQL vì vậy áp dụng mặc định ON UPDATE NO ACTION. Với khóa thay thế dạng ID (BIGSERIAL), nhóm chủ đích không cập nhật giá trị khóa sau khi tạo; NO ACTION ngăn việc thay đổi khóa cha nếu làm mất tính toàn vẹn tham chiếu. RESTRICT ngăn xóa bản ghi cha khi còn bản ghi con tham chiếu, phù hợp dữ liệu y tế và lịch sử nghiệp vụ.

| **STT** | **Bảng con** | **Cột FK** | **Bảng cha** | **Cột được tham chiếu** | **ON DELETE** | **ON UPDATE** | **Lý do lựa chọn** |
|---------|--------------|------------|--------------|-------------------------|---------------|---------------|--------------------|
| 1 | khoa_phong | parent_id | khoa_phong | khoa_phong_id | RESTRICT | NO ACTION (mặc định) | Không cho xóa khoa/phòng cha khi còn đơn vị cấp dưới; tránh đứt cây tổ chức. |
| 2 | nhan_vien | khoa_phong_id | khoa_phong | khoa_phong_id | RESTRICT | NO ACTION (mặc định) | Không xóa khoa/phòng đang được nhân viên trực thuộc; cần điều chuyển nhân sự trước. |
| 3 | tai_khoan | nhan_vien_id | nhan_vien | nhan_vien_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn liên kết tài khoản–nhân viên; tránh mất dấu chủ thể tài khoản. |
| 4 | tai_khoan | vai_tro_id | vai_tro | vai_tro_id | RESTRICT | NO ACTION (mặc định) | Không xóa vai trò đang được cấp cho tài khoản; phải đổi vai trò trước. |
| 5 | the_bhyt | benh_nhan_id | benh_nhan | benh_nhan_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn lịch sử thẻ bảo hiểm gắn với hồ sơ bệnh nhân. |
| 6 | lich_truc | nhan_vien_id | nhan_vien | nhan_vien_id | RESTRICT | NO ACTION (mặc định) | Giữ lịch sử phân công trực của nhân viên. |
| 7 | lich_truc | khoa_phong_id | khoa_phong | khoa_phong_id | RESTRICT | NO ACTION (mặc định) | Giữ lịch sử lịch trực gắn với khoa/phòng. |
| 8 | lich_hen | benh_nhan_id | benh_nhan | benh_nhan_id | RESTRICT | NO ACTION (mặc định) | Không xóa bệnh nhân khi còn lịch hẹn liên quan. |
| 9 | lich_hen | bac_si_id | nhan_vien | nhan_vien_id | RESTRICT | NO ACTION (mặc định) | Không xóa nhân viên đang được tham chiếu với tư cách bác sĩ. |
| 10 | lich_hen | khoa_phong_id | khoa_phong | khoa_phong_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn nơi tiếp nhận lịch hẹn. |
| 11 | ca_kham | benh_nhan_id | benh_nhan | benh_nhan_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn hồ sơ khám của bệnh nhân. |
| 12 | ca_kham | bac_si_id | nhan_vien | nhan_vien_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn bác sĩ phụ trách ca khám. |
| 13 | ca_kham | khoa_phong_id | khoa_phong | khoa_phong_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn khoa/phòng thực hiện ca khám. |
| 14 | ca_kham | lich_hen_id | lich_hen | lich_hen_id | RESTRICT | NO ACTION (mặc định) | Không xóa lịch hẹn đã được chuyển thành ca khám. |
| 15 | chi_tiet_chi_dinh | ca_kham_id | ca_kham | ca_kham_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn chỉ định và kết quả cận lâm sàng thuộc ca khám. |
| 16 | chi_tiet_chi_dinh | dich_vu_cls_id | dich_vu_cls | dich_vu_cls_id | RESTRICT | NO ACTION (mặc định) | Không xóa danh mục dịch vụ đã được sử dụng trong chỉ định. |
| 17 | chi_tiet_chi_dinh | ktv_id | nhan_vien | nhan_vien_id | RESTRICT | NO ACTION (mặc định) | Giữ thông tin nhân viên kỹ thuật viên thực hiện; cho phép NULL khi chưa phân công. |
| 18 | phieu_nhap_kho | nha_cung_cap_id | nha_cung_cap | nha_cung_cap_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn nguồn gốc nhà cung cấp của phiếu nhập. |
| 19 | phieu_nhap_kho | nguoi_nhap_id | nhan_vien | nhan_vien_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn trách nhiệm nhân viên lập phiếu nhập. |
| 20 | lo_thuoc | thuoc_id | thuoc | thuoc_id | RESTRICT | NO ACTION (mặc định) | Không xóa thuốc còn có lô tồn kho hoặc lịch sử. |
| 21 | don_thuoc | ca_kham_id | ca_kham | ca_kham_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn đơn thuốc gắn với ca khám. |
| 22 | don_thuoc | bac_si_id | nhan_vien | nhan_vien_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn bác sĩ kê đơn. |
| 23 | don_thuoc | duoc_si_xuat_id | nhan_vien | nhan_vien_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn người dược sĩ xuất thuốc. |
| 24 | chi_tiet_don_thuoc | don_thuoc_id | don_thuoc | don_thuoc_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn các dòng thuốc thuộc đơn. |
| 25 | chi_tiet_don_thuoc | thuoc_id | thuoc | thuoc_id | RESTRICT | NO ACTION (mặc định) | Không xóa thuốc đã xuất hiện trong đơn thuốc. |
| 26 | chi_tiet_xuat_lo | chi_tiet_dt_id | chi_tiet_don_thuoc | chi_tiet_dt_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn chi tiết phân bổ xuất kho của dòng thuốc. |
| 27 | chi_tiet_xuat_lo | lo_thuoc_id | lo_thuoc | lo_thuoc_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn truy xuất lô thuốc đã xuất (FEFO). |
| 28 | hoa_don | ca_kham_id | ca_kham | ca_kham_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn hóa đơn và lịch sử tài chính của ca khám. |
| 29 | hoa_don | thu_ngan_id | nhan_vien | nhan_vien_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn thông tin nhân viên thu ngân; NULL nếu chưa gán. |
| 30 | audit_log | nguoi_thuc_hien | tai_khoan | tai_khoan_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn dấu vết tài khoản thực hiện kiểm toán; không xóa tài khoản còn được log tham chiếu. |
| 31 | chi_tiet_phieu_nhap | phieu_nhap_id | phieu_nhap_kho | phieu_nhap_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn chi tiết của phiếu nhập kho. |
| 32 | chi_tiet_phieu_nhap | lo_thuoc_id | lo_thuoc | lo_thuoc_id | RESTRICT | NO ACTION (mặc định) | Bảo toàn liên kết chi tiết nhập với đúng lô thuốc. |

## 4. Đặc tả JSONB của audit_log.data_changes theo BR06

### 4.1. Phạm vi phát sinh nhật ký

Theo BR06, trigger fn_ghi_audit ghi nhật ký tự động trong CSDL khi có thao tác **UPDATE hoặc DELETE** trên đúng ba bảng:

- don_thuoc: chỉnh sửa hoặc xóa đơn thuốc.

- chi_tiet_don_thuoc: chỉnh sửa hoặc xóa dòng chi tiết đơn thuốc.

- chi_tiet_chi_dinh: chỉnh sửa hoặc xóa chỉ định cận lâm sàng (bao gồm thao tác hủy chỉ định được thể hiện bằng UPDATE/DELETE theo thiết kế trigger).

Không ghi nhật ký cho thao tác INSERT. Với thao tác UPDATE nhưng không có cột nào thực sự đổi giá trị, trigger không tạo bản ghi audit. Nhật ký được ghi thêm; không sửa hoặc xóa các bản ghi audit đã phát sinh.

### 4.2. Cấu trúc JSONB thống nhất

old và new là **toàn bộ dữ liệu của dòng**, tương ứng với to_jsonb(OLD) và to_jsonb(NEW), không chỉ chứa một vài cột được thay đổi. changed là một object; mỗi khóa là tên cột có giá trị thay đổi, giá trị của khóa là object gồm giá trị cũ và mới của chính cột đó.

```json
{
  "old": {
    "don_thuoc_id": 101,
    "ma_don_thuoc": "DT001",
    "ca_kham_id": 201,
    "bac_si_id": 11,
    "duoc_si_xuat_id": null,
    "ngay_ke": "2026-12-07T08:30:00+07:00",
    "thoi_gian_xuat": null,
    "loi_dan": "Uống thuốc đúng liều",
    "trang_thai": "CHO_XUAT",
    "ly_do_huy": null
  },
  "new": {
    "don_thuoc_id": 101,
    "ma_don_thuoc": "DT001",
    "ca_kham_id": 201,
    "bac_si_id": 11,
    "duoc_si_xuat_id": null,
    "ngay_ke": "2026-12-07T08:30:00+07:00",
    "thoi_gian_xuat": null,
    "loi_dan": "Uống thuốc đúng liều",
    "trang_thai": "CHO_XUAT",
    "ly_do_huy": "Bác sĩ điều chỉnh phác đồ"
  },
  "changed": {
    "ly_do_huy": {
      "old": null,
      "new": "Bác sĩ điều chỉnh phác đồ"
    }
  }
}
```

Quy ước từng thành phần:

- old: object chứa **toàn bộ các cột** của dòng trước thao tác.

- new: object chứa **toàn bộ các cột** của dòng sau thao tác đối với UPDATE; bằng null đối với DELETE.

- changed: object ánh xạ tên cột sang { "old": giá_trị_cũ, "new": giá_trị_mới }. Chỉ đưa vào các cột có giá trị thực sự khác nhau; không dùng mảng tên cột.

- Với DELETE, changed là object rỗng {} vì không có dòng mới để so sánh; old vẫn là toàn bộ dòng bị xóa.

- Không có cấu trúc audit cho INSERT vì BR06 không yêu cầu ghi log thao tác này.

### 4.3. Ví dụ UPDATE

Ví dụ cập nhật lời dặn của đơn thuốc. Hai object old và new vẫn chứa đầy đủ các cột của dòng; changed chỉ chứa cột loi_dan:

```json
{
  "old": {
    "don_thuoc_id": 101,
    "ma_don_thuoc": "DT001",
    "ca_kham_id": 201,
    "bac_si_id": 11,
    "duoc_si_xuat_id": null,
    "ngay_ke": "2026-12-07T08:30:00+07:00",
    "thoi_gian_xuat": null,
    "loi_dan": "Uống sau ăn",
    "trang_thai": "CHO_XUAT",
    "ly_do_huy": null
  },
  "new": {
    "don_thuoc_id": 101,
    "ma_don_thuoc": "DT001",
    "ca_kham_id": 201,
    "bac_si_id": 11,
    "duoc_si_xuat_id": null,
    "ngay_ke": "2026-12-07T08:30:00+07:00",
    "thoi_gian_xuat": null,
    "loi_dan": "Uống sau ăn 30 phút",
    "trang_thai": "CHO_XUAT",
    "ly_do_huy": null
  },
  "changed": {
    "loi_dan": {
      "old": "Uống sau ăn",
      "new": "Uống sau ăn 30 phút"
    }
  }
}
```

### 4.4. Ví dụ DELETE

Khi xóa một dòng chi_tiet_chi_dinh, old lưu toàn bộ dòng trước khi xóa, new bằng null và changed là object rỗng:

```json
{
  "old": {
    "chi_tiet_cd_id": 301,
    "ca_kham_id": 201,
    "dich_vu_cls_id": 5,
    "ktv_id": null,
    "so_luong": 1,
    "don_gia": 150000.00,
    "ket_qua": null,
    "ket_luan": null,
    "trang_thai": "CHO_THUC_HIEN",
    "ly_do_huy": null
  },
  "new": null,
  "changed": {}
}
```

### 4.5. Thông tin kiểm toán đi kèm

- ten_bang: tên bảng phát sinh thao tác; chỉ thuộc một trong ba bảng nêu tại mục 4.1.

- ban_ghi_id: khóa định danh dòng bị tác động, lưu dạng chuỗi.

- hanh_dong: chỉ nhận UPDATE hoặc DELETE theo phạm vi BR06; không phát sinh bản ghi INSERT.

- nguoi_thuc_hien: mã tài khoản ứng dụng thực hiện thao tác. Theo BR06, ứng dụng đặt app.current_user_id trong phạm vi giao dịch bằng set_config(..., true); trigger đọc giá trị này để ghi nhận người thực hiện.

- thoi_diem: thời điểm phát sinh thao tác, dùng kiểu TIMESTAMPTZ.

- data_changes: object JSONB theo cấu trúc đã mô tả ở trên.

Lưu ý: kiểu cột JSONB NOT NULL được khai báo trong V1; phạm vi bảng, thời điểm kích hoạt và cách đóng gói old/new/changed là hành vi do trigger fn_ghi_audit thực thi theo BR06/V4. Không diễn giải cấu trúc JSON này thành một CHECK constraint nếu DDL không khai báo CHECK tương ứng.

## 5. Ghi chú chất lượng và điểm cần đối chiếu

1.  Migration có đúng 21 câu lệnh CREATE TABLE và 32 khóa ngoại có ON DELETE RESTRICT.

2.  Tất cả khóa ngoại đều không khai báo ON UPDATE, do đó hành vi mặc định là NO ACTION; cần ghi rõ đây là mặc định PostgreSQL, không phải mệnh đề viết tường minh trong DDL.

3.  lich_hen có chỉ mục UNIQUE có điều kiện theo BR01; chỉ áp dụng với lịch chưa hủy. hoa_don có chỉ mục UNIQUE có điều kiện theo BR14; chỉ áp dụng với hóa đơn chưa hủy.

4.  chi_tiet_chi_dinh có UNIQUE (ca_kham_id, dich_vu_cls_id); lich_truc có UNIQUE (nhan_vien_id, ngay_truc, ca_truc); lo_thuoc có UNIQUE (thuoc_id, so_lo); chi_tiet_don_thuoc có UNIQUE (don_thuoc_id, thuoc_id); chi_tiet_xuat_lo có UNIQUE (chi_tiet_dt_id, lo_thuoc_id); chi_tiet_phieu_nhap có UNIQUE (phieu_nhap_id, lo_thuoc_id).

5.  File có một số câu lệnh SELECT kiểm tra index/constraint ở cuối. Đây là câu lệnh truy vấn kiểm tra, không phải định nghĩa bảng và không làm tăng số lượng bảng.

6.  Trong file, phần comment đánh số -- 15. Chi tiết phiếu nhập thuốc bị trùng số với phần lô thuốc. Đây là vấn đề đánh số chú thích, không ảnh hưởng cấu trúc DDL; có thể sửa thành -- 21. Chi tiết phiếu nhập thuốc để tài liệu nhất quán.

7.  Ví dụ trong từ điển chỉ minh họa định dạng/giá trị hợp lệ, không phải dữ liệu thật của bệnh viện.

## 6. Kết luận

Từ điển dữ liệu này chuẩn hóa cách hiểu về 21 bảng và các thuộc tính, mô tả đầy đủ 32 quan hệ tham chiếu, đồng thời đề xuất hợp đồng JSON cho nhật ký kiểm toán. Khi cập nhật migration, cần cập nhật đồng thời tài liệu để bảo đảm DDL, ERD, tài liệu chuẩn hóa và từ điển dữ liệu luôn thống nhất.
