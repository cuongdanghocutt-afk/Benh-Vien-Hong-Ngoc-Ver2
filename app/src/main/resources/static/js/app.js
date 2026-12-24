(() => {
  'use strict';

  const state = {
    view: 'overview',
    overview: null,
    demoMode: false,
    chartMonths: 6,
    overviewStatus: 'ALL',
    clinicalMode: 'ca-kham',
    clinicalStatus: 'ALL',
    pharmacyFilter: 'ALL',
    billingStatus: 'ALL',
    thuocList: [],
    tiepNhanOptions: null,
    auth: loadAuth(),
  };

  // Snapshot thực tế từ PostgreSQL 18 — CHỈ dùng khi mở dạng tĩnh trên GitHub Pages (không có Spring Boot backend)
  const DEMO_DATA = {
    overview: {
      kpi: {
        tongBenhNhan: 2000, tongCaKham: 12000, dangXuLy: 1200, canChuY: 6,
        tongDonThuoc: 9120, donDaXuat: 8640, tongDoanhThu: 3284759080,
        doanhThuThangGanNhat: 181613270, nhanThangGanNhat: 'T11/26',
        tyLeBhytPct: 50.7, tyLeFefoPct: 94.7, soHoaDonDaThanhToan: 10080,
      },
      doanhThuThang: [
        { thang: '2025-12', nhan_thang: 'T12/25', so_hoa_don: 93, tong_doanh_thu: 27719770 },
        { thang: '2026-01', nhan_thang: 'T01/26', so_hoa_don: 964, tong_doanh_thu: 310774330 },
        { thang: '2026-02', nhan_thang: 'T02/26', so_hoa_don: 870, tong_doanh_thu: 280854160 },
        { thang: '2026-03', nhan_thang: 'T03/26', so_hoa_don: 965, tong_doanh_thu: 313823450 },
        { thang: '2026-04', nhan_thang: 'T04/26', so_hoa_don: 931, tong_doanh_thu: 302199990 },
        { thang: '2026-05', nhan_thang: 'T05/26', so_hoa_don: 964, tong_doanh_thu: 321915590 },
        { thang: '2026-06', nhan_thang: 'T06/26', so_hoa_don: 932, tong_doanh_thu: 301805480 },
        { thang: '2026-07', nhan_thang: 'T07/26', so_hoa_don: 963, tong_doanh_thu: 312024670 },
        { thang: '2026-08', nhan_thang: 'T08/26', so_hoa_don: 964, tong_doanh_thu: 314762000 },
        { thang: '2026-09', nhan_thang: 'T09/26', so_hoa_don: 933, tong_doanh_thu: 302812030 },
        { thang: '2026-10', nhan_thang: 'T10/26', so_hoa_don: 962, tong_doanh_thu: 319136340 },
        { thang: '2026-11', nhan_thang: 'T11/26', so_hoa_don: 539, tong_doanh_thu: 181613270 },
      ],
      doanhThuTheoKhoa: [
        { ma_khoa: 'KHOA_NOI', ten_khoa: 'Khoa Nội tổng hợp', so_hoa_don: 2680, tong_doanh_thu: 892450000 },
        { ma_khoa: 'KHOA_NGOAI', ten_khoa: 'Khoa Ngoại tổng hợp', so_hoa_don: 2240, tong_doanh_thu: 764120000 },
        { ma_khoa: 'KHOA_NHI', ten_khoa: 'Khoa Nhi', so_hoa_don: 2110, tong_doanh_thu: 688940000 },
        { ma_khoa: 'PHONG_KHAM_NOI', ten_khoa: 'Phòng khám Nội 01', so_hoa_don: 1620, tong_doanh_thu: 512380000 },
        { ma_khoa: 'PHONG_KHAM_NHI', ten_khoa: 'Phòng khám Nhi 01', so_hoa_don: 1430, tong_doanh_thu: 426869080 },
      ],
      canhBaoKho: [
        { lo_thuoc_id: 2, ma_thuoc: 'T010', ten_thuoc: 'Siro ho thảo dược', don_vi_tinh: 'Chai', nguong_canh_bao: 10, so_lo: 'SIRO-EXPIRED-01', han_su_dung: '2025-12-23', so_luong_ton: 40, muc_canh_bao: 'HET_HAN' },
        { lo_thuoc_id: 3, ma_thuoc: 'T011', ten_thuoc: 'Dung dịch sát khuẩn', don_vi_tinh: 'Chai', nguong_canh_bao: 10, so_lo: 'SATKHUAN-EXPIRED-01', han_su_dung: '2026-01-22', so_luong_ton: 25, muc_canh_bao: 'HET_HAN' },
        { lo_thuoc_id: 1, ma_thuoc: 'T002', ten_thuoc: 'Amoxicillin 500 mg', don_vi_tinh: 'Viên', nguong_canh_bao: 30, so_lo: 'AMOX-LOW-01', han_su_dung: '2028-01-27', so_luong_ton: 3, muc_canh_bao: 'TON_THAP' },
      ],
      recentCaKham: [
        { ca_kham_id: 12000, ma_ca_kham: 'CK-SEED-012000', ma_benh_nhan: 'BN000001', ten_benh_nhan: 'Trần Thị An', ten_bac_si: 'Ngô Tuấn Anh', ten_khoa: 'Phòng khám Nội 01', trang_thai: 'DANG_KHAM', trieu_chung: 'Ho khan, sốt nhẹ 2 ngày', chan_doan: 'Viêm họng cấp', tien_kham: 150000, thoi_gian_kham: '23/12/2026 08:45' },
        { ca_kham_id: 11999, ma_ca_kham: 'CK-SEED-011999', ma_benh_nhan: 'BN000002', ten_benh_nhan: 'Nguyễn Văn Bình', ten_bac_si: 'Trần Thị Lan', ten_khoa: 'Khoa Nội tổng hợp', trang_thai: 'HOAN_THANH', trieu_chung: 'Đau đầu, tăng huyết áp', chan_doan: 'Tăng huyết áp vô căn', tien_kham: 150000, thoi_gian_kham: '23/12/2026 08:20' },
        { ca_kham_id: 11998, ma_ca_kham: 'CK-SEED-011998', ma_benh_nhan: 'BN000003', ten_benh_nhan: 'Lê Thu Châu', ten_bac_si: 'Lê Quang Huy', ten_khoa: 'Khoa Ngoại tổng hợp', trang_thai: 'HOAN_THANH', trieu_chung: 'Đau khớp vai phải', chan_doan: 'Viêm quanh khớp vai', tien_kham: 150000, thoi_gian_kham: '23/12/2026 08:05' },
        { ca_kham_id: 11997, ma_ca_kham: 'CK-SEED-011997', ma_benh_nhan: 'BN000004', ten_benh_nhan: 'Phạm Đức Dũng', ten_bac_si: 'Phạm Thu Hà', ten_khoa: 'Khoa Nhi', trang_thai: 'DA_HUY', trieu_chung: 'Bệnh nhân hẹn lại lịch', chan_doan: 'Đã hủy tiếp nhận', tien_kham: 0, thoi_gian_kham: '22/12/2026 16:40' },
      ],
    },
    donThuoc: [
      { don_thuoc_id: 9120, ma_don_thuoc: 'DT-SEED-009120', ma_ca_kham: 'CK-SEED-011999', ten_benh_nhan: 'Nguyễn Văn Bình', ten_khoa: 'Khoa Nội tổng hợp', ten_bac_si: 'Trần Thị Lan', so_loai_thuoc: 2, trang_thai: 'DA_XUAT', ngay_ke: '23/12/2026 08:30' },
      { don_thuoc_id: 9119, ma_don_thuoc: 'DT-SEED-009119', ma_ca_kham: 'CK-SEED-011998', ten_benh_nhan: 'Lê Thu Châu', ten_khoa: 'Khoa Ngoại tổng hợp', ten_bac_si: 'Lê Quang Huy', so_loai_thuoc: 3, trang_thai: 'CHO_XUAT', ngay_ke: '23/12/2026 08:15' },
    ],
    benhNhan: [
      { benh_nhan_id: 1, ma_benh_nhan: 'BN000001', ho_ten: 'Trần Thị An', dia_chi: 'Số 12 đường Hoa Phượng, Hà Nội', ngay_sinh: '07/02/1950', gioi_tinh: 'NU', so_dien_thoai: '0900000001', trang_thai_bhyt: 'CON_HAN', muc_huong: 80, so_ca_kham: 6 },
      { benh_nhan_id: 2, ma_benh_nhan: 'BN000002', ho_ten: 'Nguyễn Văn Bình', dia_chi: 'Ngõ 25 phố Bạch Mai, Hà Nội', ngay_sinh: '16/03/1950', gioi_tinh: 'NAM', so_dien_thoai: '0900000002', trang_thai_bhyt: 'CON_HAN', muc_huong: 95, so_ca_kham: 7 },
      { benh_nhan_id: 3, ma_benh_nhan: 'BN000003', ho_ten: 'Lê Thu Châu', dia_chi: 'Tổ 8 phường Tân Thịnh, Thái Nguyên', ngay_sinh: '22/04/1950', gioi_tinh: 'NU', so_dien_thoai: '0900000003', trang_thai_bhyt: 'CON_HAN', muc_huong: 100, so_ca_kham: 5 },
    ],
    khoThuoc: {
      summary: { tong_lo: 20, tong_ton: 6235913, lo_het_han: 2, lo_can_han: 2, lo_ton_thap: 2 },
      lots: [
        { lo_thuoc_id: 2, ma_thuoc: 'T010', ten_thuoc: 'Siro ho thảo dược', hoat_chat: 'Cao thảo dược', don_vi_tinh: 'Chai', gia_ban: 32000, nguong_canh_bao: 10, so_lo: 'SIRO-EXPIRED-01', han_su_dung: '23/12/2025', so_luong_ton: 40, muc_canh_bao: 'HET_HAN' },
        { lo_thuoc_id: 3, ma_thuoc: 'T011', ten_thuoc: 'Dung dịch sát khuẩn', hoat_chat: 'Povidone iodine', don_vi_tinh: 'Chai', gia_ban: 18000, nguong_canh_bao: 10, so_lo: 'SATKHUAN-EXPIRED-01', han_su_dung: '22/01/2026', so_luong_ton: 25, muc_canh_bao: 'HET_HAN' },
        { lo_thuoc_id: 1, ma_thuoc: 'T002', ten_thuoc: 'Amoxicillin 500 mg', hoat_chat: 'Amoxicillin', don_vi_tinh: 'Viên', gia_ban: 2500, nguong_canh_bao: 30, so_lo: 'AMOX-LOW-01', han_su_dung: '27/01/2028', so_luong_ton: 3, muc_canh_bao: 'TON_THAP' },
        { lo_thuoc_id: 4, ma_thuoc: 'T001', ten_thuoc: 'Paracetamol 500 mg', hoat_chat: 'Paracetamol', don_vi_tinh: 'Viên', gia_ban: 1500, nguong_canh_bao: 20, so_lo: 'PARA-2028-01', han_su_dung: '15/06/2028', so_luong_ton: 485000, muc_canh_bao: 'AN_TOAN' },
      ],
      thuocList: [
        { thuoc_id: 1, ma_thuoc: 'T001', ten_thuoc: 'Paracetamol 500 mg', don_vi_tinh: 'Viên', gia_ban: 1500 },
        { thuoc_id: 2, ma_thuoc: 'T002', ten_thuoc: 'Amoxicillin 500 mg', don_vi_tinh: 'Viên', gia_ban: 2500 },
        { thuoc_id: 3, ma_thuoc: 'T003', ten_thuoc: 'Vitamin C 500 mg', don_vi_tinh: 'Viên', gia_ban: 1200 },
      ],
    },
    hoaDon: [
      { hoa_don_id: 10800, ma_hoa_don: 'HD-SEED-010800', ma_ca_kham: 'CK-SEED-011999', ten_benh_nhan: 'Nguyễn Văn Bình', ten_khoa: 'Khoa Nội tổng hợp', tien_kham: 150000, tien_cls: 180000, tien_thuoc: 95000, bhyt_chi_tra: 212500, tong_tien: 212500, trang_thai: 'DA_THANH_TOAN', thoi_gian: '23/12/2026 08:35' },
      { hoa_don_id: 10799, ma_hoa_don: 'HD-SEED-010799', ma_ca_kham: 'CK-SEED-011998', ten_benh_nhan: 'Lê Thu Châu', ten_khoa: 'Khoa Ngoại tổng hợp', tien_kham: 150000, tien_cls: 120000, tien_thuoc: 64000, bhyt_chi_tra: 167000, tong_tien: 167000, trang_thai: 'CHO_THANH_TOAN', thoi_gian: '23/12/2026 08:18' },
    ],
  };

  const VIEW_META = {
    overview: {
      title: 'Analytics Dashboard · Bệnh Viện Hồng Ngọc',
      sub: 'Sidebar Navy kết hợp KPI gradient, biểu đồ doanh thu thực v_doanh_thu_thang, Timeline FEFO & Active Table.',
    },
    encounters: {
      title: 'Ca khám & Đơn thuốc',
      sub: 'Tra cứu ca khám lâm sàng, đơn thuốc, kê đơn trực tiếp và kiểm tra lịch sử audit.',
    },
    patients: {
      title: 'Hồ sơ Bệnh nhân & Thẻ BHYT',
      sub: 'Quản lý danh sách bệnh nhân, mức hưởng BHYT và số lượt khám theo thời gian thực.',
    },
    pharmacy: {
      title: 'Kho thuốc FEFO & Cảnh báo hạn dùng',
      sub: 'Tự động sắp xếp theo hạn sử dụng gần nhất (FEFO) và lọc lô tồn thấp dưới ngưỡng cảnh báo.',
    },
    billing: {
      title: 'Hóa đơn & Thanh toán BHYT',
      sub: 'Chi tiết tiền khám, cận lâm sàng, tiền thuốc, phần BHYT chi trả và thực thu bệnh nhân.',
    },
    reports: {
      title: 'Báo cáo & Thống kê theo Khoa',
      sub: 'Tổng hợp trực tiếp từ PostgreSQL View v_doanh_thu_thang theo từng khoa/phòng.',
    },
    rbac: {
      title: 'Phân quyền RBAC & Xác thực JWT',
      sub: 'Kiểm thử cơ chế SET LOCAL ROLE (BR13) với 5 vai trò bệnh viện và tài khoản mẫu.',
    },
  };

  const RBAC_ROLES = [
    { user: 'admin', role: 'ADMIN', dbRole: 'role_admin', desc: 'Quản trị danh mục, đọc audit_log & gọi fn_lich_su_don (không truy cập trực tiếp bảng lâm sàng).' },
    { user: 'bacsi.noi', role: 'BAC_SI', dbRole: 'role_doctor', desc: 'Khám bệnh, xem hàng đợi v_hang_doi_bac_si và gọi sp_ke_don qua POST /api/don-thuoc.' },
    { user: 'duocsi', role: 'DUOC_SI', dbRole: 'role_pharmacist', desc: 'Quản lý kho thuốc FEFO, nhập lô mới và xuất thuốc theo đơn đã kê.' },
    { user: 'tiepdon', role: 'HANH_CHINH', dbRole: 'role_receptionist', desc: 'Tiếp đón bệnh nhân, quản lý thẻ BHYT, lịch hẹn, ca khám và lập hóa đơn.' },
    { user: 'ktv.xetnghiem', role: 'KTV', dbRole: 'role_technician', desc: 'Thực hiện và trả kết quả cận lâm sàng (BR13: không đọc trực tiếp bảng benh_nhan).' },
  ];

  // ===== UTILITIES =====
  const $ = (sel) => document.querySelector(sel);
  const $$ = (sel) => Array.from(document.querySelectorAll(sel));

  function esc(v) {
    return String(v ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  }

  function fmtNum(n) {
    return new Intl.NumberFormat('vi-VN').format(Number(n || 0));
  }

  function fmtVnd(n) {
    return new Intl.NumberFormat('vi-VN').format(Math.round(Number(n || 0))) + ' đ';
  }

  function fmtShortVnd(n) {
    const val = Number(n || 0);
    if (val >= 1e9) return (val / 1e9).toFixed(2).replace('.', ',') + ' Tỷ';
    if (val >= 1e6) return (val / 1e6).toFixed(1).replace('.', ',') + ' Tr';
    return fmtNum(val) + ' đ';
  }

  function initials(name) {
    const parts = String(name || 'HN').trim().split(/\s+/);
    if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
    return (parts[parts.length - 2][0] + parts[parts.length - 1][0]).toUpperCase();
  }

  function avatarColor(seed) {
    const palette = ['#3f6ad8', '#3ac47d', '#d92550', '#16aaff', '#794c8a', '#e67e22'];
    let h = 0;
    for (const ch of String(seed || '')) h = (h * 31 + ch.charCodeAt(0)) >>> 0;
    return palette[h % palette.length];
  }

  function statusPill(status) {
    const map = {
      DANG_KHAM: ['pill-warn', 'Đang khám'],
      CHO_KHAM: ['pill-info', 'Chờ khám'],
      HOAN_THANH: ['pill-ok', 'Hoàn thành'],
      DA_HUY: ['pill-err', 'Đã hủy'],
      CHO_XUAT: ['pill-warn', 'Chờ xuất'],
      DA_XUAT: ['pill-ok', 'Đã xuất'],
      DA_THANH_TOAN: ['pill-ok', 'Đã thanh toán'],
      CHO_THANH_TOAN: ['pill-warn', 'Chờ thanh toán'],
      HET_HAN: ['pill-err', 'Hết hạn'],
      CAN_HAN: ['pill-warn', 'Cận hạn'],
      TON_THAP: ['pill-warn', 'Tồn thấp'],
      AN_TOAN: ['pill-ok', 'An toàn'],
      CON_HAN: ['pill-ok', 'Còn hạn'],
      KHONG_BHYT: ['pill-muted', 'Chưa có BHYT'],
    };
    const [cls, text] = map[status] || ['pill-muted', status || '--'];
    return `<span class="pill ${cls}">${esc(text)}</span>`;
  }

  function toast(msg, type = '') {
    const rack = $('#toastRack');
    const el = document.createElement('div');
    el.className = `toast ${type}`;
    el.textContent = msg;
    rack.appendChild(el);
    requestAnimationFrame(() => el.classList.add('show'));
    setTimeout(() => {
      el.classList.remove('show');
      setTimeout(() => el.remove(), 260);
    }, 3400);
  }

  function loadAuth() {
    try {
      return JSON.parse(localStorage.getItem('hn_v2_auth') || 'null');
    } catch {
      return null;
    }
  }

  function saveAuth(auth) {
    state.auth = auth;
    if (auth) localStorage.setItem('hn_v2_auth', JSON.stringify(auth));
    else localStorage.removeItem('hn_v2_auth');
    renderAuthUI();
  }

  function renderAuthUI() {
    const a = state.auth;
    if (a) {
      const av = initials(a.hoTen || a.tenDangNhap);
      $('#sidebarUserAv').textContent = av;
      $('#sidebarUserName').textContent = a.hoTen || a.tenDangNhap;
      $('#sidebarUserRole').textContent = `${a.maVaiTro} · ${a.dbRoleName}`;
      $('#topUserAv').textContent = av;
      $('#topUserName').textContent = a.hoTen || a.tenDangNhap;
      $('#topUserRole').textContent = `${a.maVaiTro} · Hồng Ngọc`;
    } else {
      $('#sidebarUserAv').textContent = 'KH';
      $('#sidebarUserName').textContent = 'Chế độ xem trực tiếp';
      $('#sidebarUserRole').textContent = 'Bấm để đăng nhập JWT';
      $('#topUserAv').textContent = 'KH';
      $('#topUserName').textContent = 'Đăng nhập JWT';
      $('#topUserRole').textContent = 'Bệnh Viện Hồng Ngọc';
    }
  }

  function enableDemoMode() {
    if (state.demoMode) return;
    state.demoMode = true;
    const pill = $('#systemStatusPill');
    if (pill) pill.innerHTML = '<i></i>Demo Web (GitHub Pages)';
  }

  function demoApi(url, opts = {}) {
    enableDemoMode();
    const u = new URL(url, window.location.origin);
    const p = u.pathname;
    const q = (u.searchParams.get('q') || '').trim().toLowerCase();
    const st = (u.searchParams.get('trangThai') || 'ALL').toUpperCase();
    const filter = (u.searchParams.get('filter') || 'ALL').toUpperCase();

    if (p === '/api/dashboard/overview') return DEMO_DATA.overview;
    if (p === '/api/dashboard/ca-kham') {
      return DEMO_DATA.overview.recentCaKham.filter((r) =>
        (st === 'ALL' || r.trang_thai === st) &&
        (!q || `${r.ma_ca_kham} ${r.ten_benh_nhan} ${r.ten_bac_si} ${r.ten_khoa}`.toLowerCase().includes(q))
      );
    }
    if (p === '/api/dashboard/don-thuoc') {
      return DEMO_DATA.donThuoc.filter((r) =>
        (st === 'ALL' || r.trang_thai === st) &&
        (!q || `${r.ma_don_thuoc} ${r.ma_ca_kham} ${r.ten_benh_nhan}`.toLowerCase().includes(q))
      );
    }
    if (p === '/api/dashboard/benh-nhan') {
      return DEMO_DATA.benhNhan.filter((r) =>
        !q || `${r.ma_benh_nhan} ${r.ho_ten} ${r.so_dien_thoai}`.toLowerCase().includes(q)
      );
    }
    if (p === '/api/dashboard/kho-thuoc') {
      const lots = DEMO_DATA.khoThuoc.lots.filter((r) => {
        const matchQ = !q || `${r.ma_thuoc} ${r.ten_thuoc} ${r.so_lo}`.toLowerCase().includes(q);
        if (!matchQ) return false;
        if (filter === 'LOW') return r.muc_canh_bao === 'TON_THAP';
        if (filter === 'EXPIRED') return r.muc_canh_bao === 'HET_HAN' || r.muc_canh_bao === 'CAN_HAN';
        if (filter === 'SAFE') return r.muc_canh_bao === 'AN_TOAN';
        return true;
      });
      return { summary: DEMO_DATA.khoThuoc.summary, lots, thuocList: DEMO_DATA.khoThuoc.thuocList };
    }
    if (p === '/api/dashboard/hoa-don') {
      return DEMO_DATA.hoaDon.filter((r) =>
        (st === 'ALL' || r.trang_thai === st) &&
        (!q || `${r.ma_hoa_don} ${r.ten_benh_nhan} ${r.ten_khoa}`.toLowerCase().includes(q))
      );
    }
    if (p === '/api/auth/login' && opts.method === 'POST') {
      const body = JSON.parse(opts.body || '{}');
      const found = RBAC_ROLES.find((r) => r.user === body.tenDangNhap) || RBAC_ROLES[0];
      return {
        accessToken: 'demo-static-token',
        tenDangNhap: found.user,
        hoTen: `Demo ${found.role}`,
        maVaiTro: found.role,
        dbRoleName: found.dbRole,
      };
    }
    if (p === '/api/dashboard/tiep-nhan-options') {
      return {
        benhNhanList: DEMO_DATA.benhNhan,
        bacSiList: [
          { nhan_vien_id: 2, ma_nhan_vien: 'NV0002', ho_ten: 'Trần Thị Lan', khoa_phong_id: 2, ten_khoa: 'Khoa Nội tổng hợp' },
          { nhan_vien_id: 3, ma_nhan_vien: 'NV0003', ho_ten: 'Lê Quang Huy', khoa_phong_id: 3, ten_khoa: 'Khoa Ngoại tổng hợp' },
          { nhan_vien_id: 4, ma_nhan_vien: 'NV0004', ho_ten: 'Phạm Thu Hà', khoa_phong_id: 4, ten_khoa: 'Khoa Nhi' },
        ],
        khoaPhongList: [
          { khoa_phong_id: 2, ma_khoa: 'KHOA_NOI', ten_khoa: 'Khoa Nội tổng hợp' },
          { khoa_phong_id: 3, ma_khoa: 'KHOA_NGOAI', ten_khoa: 'Khoa Ngoại tổng hợp' },
          { khoa_phong_id: 4, ma_khoa: 'KHOA_NHI', ten_khoa: 'Khoa Nhi' },
        ],
      };
    }
    if (p === '/api/ca-kham' && opts.method === 'POST') {
      return { maCaKham: 'CK-DEMO-' + Math.floor(1000 + Math.random() * 9000) };
    }
    if (p === '/api/don-thuoc' && opts.method === 'POST') {
      return { maDonThuoc: 'DT-DEMO-' + Math.floor(1000 + Math.random() * 9000) };
    }
    if (/^\/api\/don-thuoc\/\d+\/lich-su$/.test(p)) {
      return [{ hanhDong: 'UPDATE', tenBang: 'don_thuoc', truong: 'loi_dan', nguoiSua: 'admin (Demo)', thoiDiem: '23/12/2026 09:00', giaTriCu: 'Uống sau ăn', giaTriMoi: 'Uống sau ăn 30 phút' }];
    }
    throw new Error('Không tìm thấy endpoint demo');
  }

  async function api(url, opts = {}) {
    if (state.demoMode) return demoApi(url, opts);
    const headers = Object.assign({ 'Content-Type': 'application/json' }, opts.headers || {});
    if (state.auth && state.auth.accessToken) {
      headers.Authorization = `Bearer ${state.auth.accessToken}`;
    }
    try {
      const res = await fetch(url, Object.assign({}, opts, { headers }));
      const ct = res.headers.get('content-type') || '';
      if (!ct.includes('application/json')) {
        return demoApi(url, opts);
      }
      const json = await res.json();
      if (!res.ok || json.success === false) {
        throw new Error(json.message || `Lỗi máy chủ (${res.status})`);
      }
      return json.data;
    } catch (err) {
      if (err instanceof TypeError) {
        return demoApi(url, opts);
      }
      throw err;
    }
  }

  function openModal(id) {
    const m = document.getElementById(id);
    if (m) m.classList.add('open');
  }

  function closeModal(id) {
    const m = document.getElementById(id);
    if (m) m.classList.remove('open');
  }

  // ===== VIEW SWITCHING =====
  function switchView(view) {
    state.view = view;
    $$('.nav-btn').forEach((b) => b.classList.toggle('active', b.dataset.view === view));
    $$('.view-panel').forEach((p) => p.classList.toggle('active', p.id === `view-${view}`));
    const meta = VIEW_META[view] || VIEW_META.overview;
    $('#pageTitle').textContent = meta.title;
    $('#pageSub').textContent = meta.sub;
    $('#sidebar').classList.remove('open');
    $('#sidebarScrim').classList.remove('open');

    if (view === 'overview') loadOverview();
    else if (view === 'encounters') loadClinical();
    else if (view === 'patients') loadPatients();
    else if (view === 'pharmacy') loadPharmacy();
    else if (view === 'billing') loadBilling();
    else if (view === 'reports') renderReports();
    else if (view === 'rbac') renderRbac();
  }

  // ===== OVERVIEW =====
  async function loadOverview() {
    try {
      const data = await api('/api/dashboard/overview');
      state.overview = data;
      const k = data.kpi;

      $('#kpiTongCa').textContent = fmtNum(k.tongCaKham);
      $('#kpiCaDesc').textContent = `${fmtNum(k.tongBenhNhan)} bệnh nhân · ${fmtNum(k.dangXuLy)} đang xử lý`;
      $('#kpiRevTitle').textContent = `Doanh thu ${k.nhanThangGanNhat || 'gần nhất'}`;
      $('#kpiRevVal').textContent = fmtShortVnd(k.doanhThuThangGanNhat);
      $('#kpiTongDon').textContent = fmtNum(k.tongDonThuoc);
      $('#kpiDonDesc').textContent = `${fmtNum(k.donDaXuat)} đơn đã xuất lô FEFO`;

      $('#navActiveCount').textContent = fmtNum(k.dangXuLy);
      $('#topAlertBadge').textContent = fmtNum(k.canChuY);
      $('#navFefoDot').style.display = Number(k.canChuY) > 0 ? 'inline-block' : 'none';

      $('#bhytPctVal').textContent = `${k.tyLeBhytPct}%`;
      $('#bhytPctBar').style.width = `${Math.min(100, Number(k.tyLeBhytPct || 0))}%`;
      $('#fefoPctVal').textContent = `${k.tyLeFefoPct}%`;
      $('#fefoPctBar').style.width = `${Math.min(100, Number(k.tyLeFefoPct || 0))}%`;

      renderRevenueChart();
      renderTimeline(data.canhBaoKho || [], data.recentCaKham || []);
      renderOverviewTable();
      renderReports();
    } catch (err) {
      toast(err.message, 'err');
    }
  }

  function renderRevenueChart() {
    const container = $('#revenueChartSvg');
    const tooltip = $('#chartTooltip');
    const all = (state.overview && state.overview.doanhThuThang) || [];
    const rows = all.slice(-state.chartMonths);
    if (!rows.length) {
      container.innerHTML = '<div class="empty-cell">Chưa có dữ liệu doanh thu trong v_doanh_thu_thang.</div>';
      return;
    }

    const W = 640;
    const H = 164;
    const padL = 26;
    const padR = 20;
    const padT = 20;
    const padB = 34;
    const plotW = W - padL - padR;
    const plotH = H - padT - padB;
    const maxVal = Math.max(...rows.map((r) => Number(r.tong_doanh_thu || 0)), 1);
    const step = plotW / rows.length;
    const barW = Math.min(44, Math.max(18, step * 0.48));

    const pts = rows.map((r, i) => {
      const val = Number(r.tong_doanh_thu || 0);
      const cx = padL + step * i + step / 2;
      const barH = Math.max(8, (val / maxVal) * (plotH - 8));
      const y = padT + plotH - barH;
      return { r, cx, y, barH, val };
    });

    const lineD = pts.map((p, i) => `${i === 0 ? 'M' : 'L'}${p.cx.toFixed(1)} ${p.y.toFixed(1)}`).join(' ');
    const areaD = `${lineD} L${pts[pts.length - 1].cx.toFixed(1)} ${(padT + plotH).toFixed(1)} L${pts[0].cx.toFixed(1)} ${(padT + plotH).toFixed(1)} Z`;

    container.innerHTML = `
      <svg viewBox="0 0 ${W} ${H}" width="100%" height="164" role="img" aria-label="Biểu đồ doanh thu theo tháng từ v_doanh_thu_thang">
        <defs>
          <linearGradient id="hnAreaGrad" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stop-color="#3f6ad8" stop-opacity="0.22"/>
            <stop offset="100%" stop-color="#3f6ad8" stop-opacity="0.01"/>
          </linearGradient>
        </defs>
        <g stroke="#edf0f5" stroke-width="1">
          <line x1="${padL}" y1="${padT}" x2="${W - padR}" y2="${padT}"/>
          <line x1="${padL}" y1="${padT + plotH * 0.5}" x2="${W - padR}" y2="${padT + plotH * 0.5}"/>
          <line x1="${padL}" y1="${padT + plotH}" x2="${W - padR}" y2="${padT + plotH}"/>
        </g>
        <path d="${areaD}" fill="url(#hnAreaGrad)"/>
        <g>
          ${pts.map((p, idx) => `
            <rect class="chart-bar-hit" tabindex="0" data-idx="${idx}"
              x="${(p.cx - barW / 2).toFixed(1)}" y="${p.y.toFixed(1)}"
              width="${barW.toFixed(1)}" height="${p.barH.toFixed(1)}" rx="5" fill="#d9efff"/>
          `).join('')}
        </g>
        <path d="${lineD}" fill="none" stroke="#3f6ad8" stroke-width="2.5"/>
        <g>
          ${pts.map((p, idx) => `
            <circle class="chart-bar-hit" data-idx="${idx}" cx="${p.cx.toFixed(1)}" cy="${p.y.toFixed(1)}"
              r="4.5" fill="#ffffff" stroke="#3f6ad8" stroke-width="2.5"/>
          `).join('')}
        </g>
        <g font-size="${rows.length > 8 ? 10 : 11}" fill="#5c6882" text-anchor="middle" font-family="Be Vietnam Pro, sans-serif">
          ${pts.map((p) => `<text x="${p.cx.toFixed(1)}" y="${H - 10}">${esc(p.r.nhan_thang)}</text>`).join('')}
        </g>
      </svg>
    `;

    const stage = $('#revenueChartStage');
    const showTip = (idx) => {
      const p = pts[idx];
      if (!p) return;
      tooltip.innerHTML = `<strong>${esc(p.r.nhan_thang)}</strong> · ${fmtNum(p.r.so_hoa_don)} hóa đơn<br>Doanh thu: <strong>${fmtVnd(p.val)}</strong>`;
      const pctX = (p.cx / W) * 100;
      const pctY = (p.y / H) * 100;
      tooltip.style.left = `${Math.min(84, Math.max(16, pctX))}%`;
      tooltip.style.top = `${Math.max(18, pctY)}%`;
      tooltip.classList.add('visible');
    };
    const hideTip = () => tooltip.classList.remove('visible');

    stage.querySelectorAll('.chart-bar-hit').forEach((el) => {
      const idx = Number(el.dataset.idx);
      el.addEventListener('mouseenter', () => showTip(idx));
      el.addEventListener('focus', () => showTip(idx));
      el.addEventListener('mouseleave', hideTip);
      el.addEventListener('blur', hideTip);
    });
  }

  function renderTimeline(alerts, recent) {
    const box = $('#overviewTimeline');
    const items = [];
    alerts.slice(0, 3).forEach((lot) => {
      const isExp = lot.muc_canh_bao === 'HET_HAN';
      const color = isExp ? '#d92550' : '#f7b924';
      const badge = isExp ? 'HẾT HẠN' : `CÒN ${lot.so_luong_ton}`;
      items.push(`
        <div class="tl-item">
          <span class="tl-dot" style="border-color:${color}"></span>
          <div class="tl-title">${esc(lot.ten_thuoc)} <span class="tl-badge" style="background:${color}">${esc(badge)}</span></div>
          <div class="tl-meta">Lô ${esc(lot.so_lo)} · HSD ${esc(lot.han_su_dung)}</div>
        </div>
      `);
    });
    recent.slice(0, 2).forEach((ck) => {
      items.push(`
        <div class="tl-item">
          <span class="tl-dot" style="border-color:#3ac47d"></span>
          <div class="tl-title">Ca ${esc(ck.ma_ca_kham)} · ${esc(ck.ten_benh_nhan)}</div>
          <div class="tl-meta">${esc(ck.ten_khoa)} · ${esc(ck.ten_bac_si)} · ${esc(ck.thoi_gian_kham)}</div>
        </div>
      `);
    });
    box.innerHTML = items.length ? items.join('') : '<div class="tl-meta">Không có cảnh báo mới.</div>';
  }

  function renderOverviewTable() {
    const tbody = $('#overviewTableBody');
    let rows = (state.overview && state.overview.recentCaKham) || [];
    if (state.overviewStatus !== 'ALL') {
      rows = rows.filter((r) => r.trang_thai === state.overviewStatus);
    }
    if (!rows.length) {
      tbody.innerHTML = '<tr><td colspan="6" class="empty-cell">Không có ca khám phù hợp bộ lọc.</td></tr>';
      return;
    }
    tbody.innerHTML = rows.slice(0, 6).map((r) => `
      <tr>
        <td class="mono">${esc(r.ma_ca_kham)}</td>
        <td>
          <div class="row-user">
            <div class="mini-av" style="background:${avatarColor(r.ten_benh_nhan)}">${esc(initials(r.ten_benh_nhan))}</div>
            <div>
              <div class="row-name">${esc(r.ten_benh_nhan)}</div>
              <div class="row-sub">${esc(r.ten_bac_si)}</div>
            </div>
          </div>
        </td>
        <td>${esc(r.ten_khoa)}</td>
        <td>${statusPill(r.trang_thai)}</td>
        <td class="tabular" style="text-align:right">${esc(r.thoi_gian_kham)}</td>
        <td style="text-align:right">
          <button type="button" class="btn btn-indigo btn-sm" data-detail-ca="${r.ca_kham_id}">Details</button>
        </td>
      </tr>
    `).join('');

    tbody.querySelectorAll('[data-detail-ca]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const id = Number(btn.dataset.detailCa);
        const rec = (state.overview.recentCaKham || []).find((x) => Number(x.ca_kham_id) === id);
        if (rec) showEncounterDetail(rec);
      });
    });
  }

  function showEncounterDetail(r) {
    $('#detailModalTitle').textContent = `Chi tiết ca khám ${r.ma_ca_kham}`;
    $('#detailModalBody').innerHTML = `
      <div class="detail-kv">
        <div class="detail-k">ID Ca khám</div><div class="detail-v mono">#${esc(r.ca_kham_id)}</div>
        <div class="detail-k">Bệnh nhân</div><div class="detail-v"><strong>${esc(r.ten_benh_nhan)}</strong> (${esc(r.ma_benh_nhan)})</div>
        <div class="detail-k">Khoa / Phòng</div><div class="detail-v">${esc(r.ten_khoa)}</div>
        <div class="detail-k">Bác sĩ phụ trách</div><div class="detail-v">${esc(r.ten_bac_si)}</div>
        <div class="detail-k">Trạng thái</div><div class="detail-v">${statusPill(r.trang_thai)}</div>
        <div class="detail-k">Thời gian khám</div><div class="detail-v tabular">${esc(r.thoi_gian_kham)}</div>
        <div class="detail-k">Triệu chứng</div><div class="detail-v">${esc(r.trieu_chung || 'Chưa ghi nhận')}</div>
        <div class="detail-k">Chẩn đoán</div><div class="detail-v">${esc(r.chan_doan || 'Chưa ghi nhận')}</div>
        <div class="detail-k">Tiền khám</div><div class="detail-v tabular"><strong>${fmtVnd(r.tien_kham)}</strong></div>
      </div>
    `;
    openModal('detailModal');
  }

  // ===== CLINICAL (CA KHAM & DON THUOC) =====
  async function loadClinical() {
    const q = encodeURIComponent($('#clinicalSearch').value.trim());
    const st = encodeURIComponent(state.clinicalStatus);
    const thead = $('#clinicalThead');
    const tbody = $('#clinicalTbody');

    try {
      if (state.clinicalMode === 'ca-kham') {
        thead.innerHTML = '<tr><th>Mã ca</th><th>Bệnh nhân &amp; Bác sĩ</th><th>Khoa</th><th>Trạng thái</th><th style="text-align:right">Thời gian</th><th style="text-align:right">Thao tác</th></tr>';
        const rows = await api(`/api/dashboard/ca-kham?q=${q}&trangThai=${st}&limit=30`);
        if (!rows.length) {
          tbody.innerHTML = '<tr><td colspan="6" class="empty-cell">Không tìm thấy ca khám nào.</td></tr>';
          return;
        }
        tbody.innerHTML = rows.map((r) => `
          <tr>
            <td class="mono">${esc(r.ma_ca_kham)}</td>
            <td><div class="row-user"><div class="mini-av" style="background:${avatarColor(r.ten_benh_nhan)}">${esc(initials(r.ten_benh_nhan))}</div><div><div class="row-name">${esc(r.ten_benh_nhan)}</div><div class="row-sub">${esc(r.ten_bac_si)}</div></div></div></td>
            <td>${esc(r.ten_khoa)}</td>
            <td>${statusPill(r.trang_thai)}</td>
            <td class="tabular" style="text-align:right">${esc(r.thoi_gian_kham)}</td>
            <td style="text-align:right"><button type="button" class="btn btn-indigo btn-sm" data-c-detail="${r.ca_kham_id}">Details</button></td>
          </tr>
        `).join('');
        tbody.querySelectorAll('[data-c-detail]').forEach((b) => {
          b.addEventListener('click', () => {
            const rec = rows.find((x) => Number(x.ca_kham_id) === Number(b.dataset.cDetail));
            if (rec) showEncounterDetail(rec);
          });
        });
      } else {
        thead.innerHTML = '<tr><th>Mã đơn</th><th>Bệnh nhân &amp; Ca khám</th><th>Bác sĩ kê</th><th>Số thuốc</th><th>Trạng thái</th><th style="text-align:right">Audit</th></tr>';
        const rows = await api(`/api/dashboard/don-thuoc?q=${q}&trangThai=${st}&limit=30`);
        if (!rows.length) {
          tbody.innerHTML = '<tr><td colspan="6" class="empty-cell">Không tìm thấy đơn thuốc nào.</td></tr>';
          return;
        }
        tbody.innerHTML = rows.map((r) => `
          <tr>
            <td class="mono">${esc(r.ma_don_thuoc)}</td>
            <td><div class="row-name">${esc(r.ten_benh_nhan)}</div><div class="row-sub">${esc(r.ma_ca_kham)} · ${esc(r.ten_khoa)}</div></td>
            <td>${esc(r.ten_bac_si)}</td>
            <td class="tabular">${fmtNum(r.so_loai_thuoc)} loại</td>
            <td>${statusPill(r.trang_thai)}</td>
            <td style="text-align:right"><button type="button" class="btn btn-outline btn-sm" data-audit-id="${r.don_thuoc_id}">Lịch sử</button></td>
          </tr>
        `).join('');
        tbody.querySelectorAll('[data-audit-id]').forEach((b) => {
          b.addEventListener('click', () => loadAuditHistory(Number(b.dataset.auditId)));
        });
      }
    } catch (err) {
      toast(err.message, 'err');
    }
  }

  async function loadAuditHistory(donThuocId) {
    $('#auditModalTitle').textContent = `Lịch sử sửa đơn #${donThuocId} (fn_lich_su_don)`;
    $('#auditModalBody').innerHTML = '<div class="tl-meta">Đang truy vấn audit_log...</div>';
    openModal('auditModal');
    try {
      const items = await api(`/api/don-thuoc/${donThuocId}/lich-su`);
      if (!items.length) {
        $('#auditModalBody').innerHTML = '<div class="empty-cell">Đơn thuốc này chưa có bản ghi chỉnh sửa nào trong audit_log.</div>';
        return;
      }
      $('#auditModalBody').innerHTML = `<div class="timeline">${items.map((it) => `
        <div class="tl-item">
          <span class="tl-dot" style="border-color: var(--brand-indigo)"></span>
          <div class="tl-title">${esc(it.hanhDong)} · ${esc(it.tenBang)} (${esc(it.truong || 'row')})</div>
          <div class="tl-meta">${esc(it.nguoiSua)} · ${esc(it.thoiDiem)}</div>
          <div class="tl-meta">Cũ: ${esc(it.giaTriCu || '--')} → Mới: <strong>${esc(it.giaTriMoi || '--')}</strong></div>
        </div>
      `).join('')}</div>`;
    } catch (err) {
      $('#auditModalBody').innerHTML = `<div class="empty-cell" style="color: var(--brand-crimson)">${esc(err.message)}<br><small>Lưu ý: Chỉ vai trò <strong>ADMIN</strong> mới được gọi API lịch sử sửa đơn (BR13).</small></div>`;
    }
  }

  // ===== PATIENTS =====
  async function loadPatients() {
    const q = encodeURIComponent($('#patientSearch').value.trim());
    const tbody = $('#patientsTbody');
    try {
      const rows = await api(`/api/dashboard/benh-nhan?q=${q}&limit=30`);
      if (!rows.length) {
        tbody.innerHTML = '<tr><td colspan="6" class="empty-cell">Không tìm thấy bệnh nhân.</td></tr>';
        return;
      }
      tbody.innerHTML = rows.map((r) => `
        <tr>
          <td class="mono">${esc(r.ma_benh_nhan)}</td>
          <td><div class="row-user"><div class="mini-av" style="background:${avatarColor(r.ho_ten)}">${esc(initials(r.ho_ten))}</div><div><div class="row-name">${esc(r.ho_ten)}</div><div class="row-sub">${esc(r.dia_chi || '')}</div></div></div></td>
          <td class="tabular">${esc(r.ngay_sinh)} · ${r.gioi_tinh === 'NAM' ? 'Nam' : 'Nữ'}</td>
          <td class="tabular">${esc(r.so_dien_thoai || '--')}</td>
          <td>${statusPill(r.trang_thai_bhyt)} ${r.muc_huong ? `<span class="row-sub">(${r.muc_huong}%)</span>` : ''}</td>
          <td class="tabular" style="text-align:right"><strong>${fmtNum(r.so_ca_kham)}</strong></td>
        </tr>
      `).join('');
    } catch (err) {
      toast(err.message, 'err');
    }
  }

  // ===== PHARMACY FEFO =====
  async function loadPharmacy() {
    const q = encodeURIComponent($('#pharmacySearch').value.trim());
    const f = encodeURIComponent(state.pharmacyFilter);
    const tbody = $('#pharmacyTbody');
    try {
      const data = await api(`/api/dashboard/kho-thuoc?q=${q}&filter=${f}`);
      const s = data.summary || {};
      state.thuocList = data.thuocList || [];
      populateThuocSelect();

      $('#phTongLo').textContent = fmtNum(s.tong_lo);
      $('#phTongTon').textContent = fmtNum(s.tong_ton);
      const alertCnt = Number(s.lo_het_han || 0) + Number(s.lo_can_han || 0) + Number(s.lo_ton_thap || 0);
      $('#phCanhBao').textContent = `${fmtNum(alertCnt)} lô`;

      const lots = data.lots || [];
      if (!lots.length) {
        tbody.innerHTML = '<tr><td colspan="6" class="empty-cell">Không có lô thuốc nào khớp bộ lọc.</td></tr>';
        return;
      }
      tbody.innerHTML = lots.map((r) => `
        <tr>
          <td><div class="mono">${esc(r.so_lo)}</div><div class="row-sub">${esc(r.ma_thuoc)}</div></td>
          <td><div class="row-name">${esc(r.ten_thuoc)}</div><div class="row-sub">${esc(r.hoat_chat || '')} · ${esc(r.don_vi_tinh)}</div></td>
          <td class="tabular">${esc(r.han_su_dung)}</td>
          <td class="tabular"><strong>${fmtNum(r.so_luong_ton)}</strong> / ngưỡng ${fmtNum(r.nguong_canh_bao)}</td>
          <td>${statusPill(r.muc_canh_bao)}</td>
          <td class="tabular" style="text-align:right">${fmtVnd(r.gia_ban)}</td>
        </tr>
      `).join('');
    } catch (err) {
      toast(err.message, 'err');
    }
  }

  function populateThuocSelect() {
    const sel = $('#keDonThuocId');
    if (!sel || !state.thuocList.length) return;
    sel.innerHTML = state.thuocList.map((t) =>
      `<option value="${t.thuoc_id}">${esc(t.ma_thuoc)} — ${esc(t.ten_thuoc)} (${fmtVnd(t.gia_ban)}/${esc(t.don_vi_tinh)})</option>`
    ).join('');
  }

  // ===== BILLING =====
  async function loadBilling() {
    const q = encodeURIComponent($('#billingSearch').value.trim());
    const st = encodeURIComponent(state.billingStatus);
    const tbody = $('#billingTbody');
    try {
      const rows = await api(`/api/dashboard/hoa-don?q=${q}&trangThai=${st}&limit=30`);
      if (!rows.length) {
        tbody.innerHTML = '<tr><td colspan="6" class="empty-cell">Không tìm thấy hóa đơn.</td></tr>';
        return;
      }
      tbody.innerHTML = rows.map((r) => {
        const gross = Number(r.tien_kham || 0) + Number(r.tien_cls || 0) + Number(r.tien_thuoc || 0);
        return `
          <tr>
            <td><div class="mono">${esc(r.ma_hoa_don)}</div><div class="row-sub">${esc(r.thoi_gian)}</div></td>
            <td><div class="row-name">${esc(r.ten_benh_nhan)}</div><div class="row-sub">${esc(r.ma_ca_kham)} · ${esc(r.ten_khoa)}</div></td>
            <td class="tabular" style="text-align:right">${fmtVnd(gross)}</td>
            <td class="tabular" style="text-align:right; color: var(--brand-green-dark)">-${fmtVnd(r.bhyt_chi_tra)}</td>
            <td class="tabular" style="text-align:right"><strong>${fmtVnd(r.tong_tien)}</strong></td>
            <td>${statusPill(r.trang_thai)}</td>
          </tr>
        `;
      }).join('');
    } catch (err) {
      toast(err.message, 'err');
    }
  }

  // ===== REPORTS =====
  function renderReports() {
    const box = $('#deptReportList');
    const rows = (state.overview && state.overview.doanhThuTheoKhoa) || [];
    if (!rows.length) {
      box.innerHTML = '<div class="empty-cell">Chưa có dữ liệu báo cáo theo khoa.</div>';
      return;
    }
    const maxRev = Math.max(...rows.map((r) => Number(r.tong_doanh_thu || 0)), 1);
    box.innerHTML = rows.map((r) => {
      const pct = Math.round((Number(r.tong_doanh_thu || 0) / maxRev) * 100);
      return `
        <div>
          <div class="dept-row-top">
            <span><strong>${esc(r.ten_khoa)}</strong> <span class="row-sub">(${fmtNum(r.so_hoa_don)} hóa đơn)</span></span>
            <span class="tabular"><strong>${fmtVnd(r.tong_doanh_thu)}</strong></span>
          </div>
          <div class="prog-track"><div class="prog-fill" style="width:${pct}%; background: var(--brand-indigo)"></div></div>
        </div>
      `;
    }).join('');
  }

  // ===== RBAC VIEW =====
  function renderRbac() {
    const grid = $('#rbacGrid');
    grid.innerHTML = RBAC_ROLES.map((r) => `
      <div class="role-card">
        <div style="display:flex; justify-content:space-between; align-items:center;">
          <strong style="color:var(--ink-primary)">${esc(r.role)}</strong>
          <span class="mono">${esc(r.dbRole)}</span>
        </div>
        <div class="row-sub">Tài khoản: <strong>${esc(r.user)}</strong></div>
        <p style="margin:4px 0 8px; font-size:12.5px; color:var(--ink-muted)">${esc(r.desc)}</p>
        <button type="button" class="btn btn-indigo btn-sm" data-quick-login="${esc(r.user)}">Đăng nhập vai trò này</button>
      </div>
    `).join('');

    grid.querySelectorAll('[data-quick-login]').forEach((btn) => {
      btn.addEventListener('click', () => quickLogin(btn.dataset.quickLogin, 'BenhVien@123'));
    });
  }

  async function quickLogin(username, password) {
    try {
      const res = await api('/api/auth/login', {
        method: 'POST',
        body: JSON.stringify({ tenDangNhap: username, matKhau: password }),
      });
      saveAuth(res);
      closeModal('loginModal');
      toast(`Đã đăng nhập: ${res.hoTen} (${res.maVaiTro})`, 'ok');
    } catch (err) {
      toast(err.message, 'err');
    }
  }

  // ===== EVENT WIRING =====
  function bindEvents() {
    $$('.nav-btn').forEach((btn) => {
      if (btn.dataset.view) btn.addEventListener('click', () => switchView(btn.dataset.view));
    });
    const swaggerLink = $('#swaggerNavLink');
    if (swaggerLink) {
      swaggerLink.addEventListener('click', (e) => {
        if (state.demoMode) {
          e.preventDefault();
          toast('Swagger UI chỉ khả dụng khi chạy backend Spring Boot local (http://localhost:8080/swagger-ui.html).', 'ok');
        }
      });
    }
    $$('[data-jump]').forEach((btn) => btn.addEventListener('click', () => switchView(btn.dataset.jump)));

    $('#mobileMenuBtn').addEventListener('click', () => {
      $('#sidebar').classList.toggle('open');
      $('#sidebarScrim').classList.toggle('open');
    });
    $('#sidebarScrim').addEventListener('click', () => {
      $('#sidebar').classList.remove('open');
      $('#sidebarScrim').classList.remove('open');
    });

    $('#refreshBtn').addEventListener('click', () => {
      switchView(state.view);
      toast('Đã làm mới dữ liệu từ PostgreSQL 18', 'ok');
    });

    $('#fontNormalBtn').addEventListener('click', () => {
      document.documentElement.classList.remove('font-lg');
      $('#fontNormalBtn').classList.add('active');
      $('#fontLargeBtn').classList.remove('active');
    });
    $('#fontLargeBtn').addEventListener('click', () => {
      document.documentElement.classList.add('font-lg');
      $('#fontLargeBtn').classList.add('active');
      $('#fontNormalBtn').classList.remove('active');
    });

    $('#chartPeriodTabs').addEventListener('click', (e) => {
      const btn = e.target.closest('button[data-months]');
      if (!btn) return;
      state.chartMonths = Number(btn.dataset.months);
      $$('#chartPeriodTabs button').forEach((b) => b.classList.toggle('active', b === btn));
      renderRevenueChart();
    });

    $('#overviewStatusTabs').addEventListener('click', (e) => {
      const btn = e.target.closest('button[data-status]');
      if (!btn) return;
      state.overviewStatus = btn.dataset.status;
      $$('#overviewStatusTabs button').forEach((b) => b.classList.toggle('active', b === btn));
      renderOverviewTable();
    });

    $('#clinicalModeTabs').addEventListener('click', (e) => {
      const btn = e.target.closest('button[data-mode]');
      if (!btn) return;
      state.clinicalMode = btn.dataset.mode;
      state.clinicalStatus = 'ALL';
      $$('#clinicalModeTabs button').forEach((b) => b.classList.toggle('active', b === btn));
      $('#clinicalStatusFilter').innerHTML = state.clinicalMode === 'ca-kham'
        ? '<button type="button" class="active" data-val="ALL">Tất cả</button><button type="button" data-val="CHO_KHAM">Chờ khám</button><button type="button" data-val="DANG_KHAM">Đang khám</button><button type="button" data-val="HOAN_THANH">Hoàn thành</button><button type="button" data-val="DA_HUY">Đã hủy</button>'
        : '<button type="button" class="active" data-val="ALL">Tất cả</button><button type="button" data-val="CHO_XUAT">Chờ xuất</button><button type="button" data-val="DA_XUAT">Đã xuất</button><button type="button" data-val="DA_HUY">Đã hủy</button>';
      loadClinical();
    });

    $('#clinicalStatusFilter').addEventListener('click', (e) => {
      const btn = e.target.closest('button[data-val]');
      if (!btn) return;
      state.clinicalStatus = btn.dataset.val;
      $$('#clinicalStatusFilter button').forEach((b) => b.classList.toggle('active', b === btn));
      loadClinical();
    });

    $('#pharmacyFilterTabs').addEventListener('click', (e) => {
      const btn = e.target.closest('button[data-filter]');
      if (!btn) return;
      state.pharmacyFilter = btn.dataset.filter;
      $$('#pharmacyFilterTabs button').forEach((b) => b.classList.toggle('active', b === btn));
      loadPharmacy();
    });

    $('#billingStatusTabs').addEventListener('click', (e) => {
      const btn = e.target.closest('button[data-val]');
      if (!btn) return;
      state.billingStatus = btn.dataset.val;
      $$('#billingStatusTabs button').forEach((b) => b.classList.toggle('active', b === btn));
      loadBilling();
    });

    let debounceTimer;
    const debounce = (fn) => () => {
      clearTimeout(debounceTimer);
      debounceTimer = setTimeout(fn, 240);
    };
    $('#clinicalSearch').addEventListener('input', debounce(loadClinical));
    $('#patientSearch').addEventListener('input', debounce(loadPatients));
    $('#pharmacySearch').addEventListener('input', debounce(loadPharmacy));
    $('#billingSearch').addEventListener('input', debounce(loadBilling));
    $('#globalSearch').addEventListener('keydown', (e) => {
      if (e.key === 'Enter') {
        $('#clinicalSearch').value = e.target.value;
        switchView('encounters');
      }
    });

    // Modals
    $('#sidebarUserBtn').addEventListener('click', () => openModal('loginModal'));
    $('#topUserBtn').addEventListener('click', () => openModal('loginModal'));
    $('#openLoginFromRbac').addEventListener('click', () => openModal('loginModal'));
    function renderTiepNhanBenhNhanSelect(filterText = '') {
      const sel = $('#tnBenhNhanId');
      const all = (state.tiepNhanOptions && state.tiepNhanOptions.benhNhanList) || [];
      const q = filterText.trim().toLowerCase();
      const list = q
        ? all.filter((b) => `${b.ma_benh_nhan} ${b.ho_ten} ${b.so_dien_thoai || ''}`.toLowerCase().includes(q))
        : all;
      if (!list.length) {
        sel.innerHTML = '<option value="">Không tìm thấy bệnh nhân phù hợp</option>';
        return;
      }
      sel.innerHTML = list.map((b) =>
        `<option value="${b.benh_nhan_id}">${esc(b.ma_benh_nhan)} — ${esc(b.ho_ten)}${b.so_dien_thoai ? ' (' + esc(b.so_dien_thoai) + ')' : ''}</option>`
      ).join('');
    }

    async function openTiepNhanModal() {
      if (!state.tiepNhanOptions) {
        try {
          state.tiepNhanOptions = await api('/api/dashboard/tiep-nhan-options');
          const bsSel = $('#tnBacSiId');
          const kpSel = $('#tnKhoaPhongId');
          const bacSiList = state.tiepNhanOptions.bacSiList || [];
          const khoaList = state.tiepNhanOptions.khoaPhongList || [];
          bsSel.innerHTML = bacSiList.map((d) =>
            `<option value="${d.nhan_vien_id}" data-khoa="${d.khoa_phong_id || ''}">${esc(d.ho_ten)}${d.ten_khoa ? ' — ' + esc(d.ten_khoa) : ''}</option>`
          ).join('');
          kpSel.innerHTML = khoaList.map((k) =>
            `<option value="${k.khoa_phong_id}">${esc(k.ten_khoa)}</option>`
          ).join('');
          if (bacSiList.length && bacSiList[0].khoa_phong_id) {
            kpSel.value = String(bacSiList[0].khoa_phong_id);
          }
        } catch (err) {
          toast('Không tải được danh mục tiếp nhận: ' + err.message, 'err');
        }
      }
      $('#tnPatientFilter').value = '';
      renderTiepNhanBenhNhanSelect('');
      openModal('tiepNhanModal');
    }

    $('#openTiepNhanBtn').addEventListener('click', openTiepNhanModal);
    const inlineBtn = $('#openTiepNhanInlineBtn');
    if (inlineBtn) inlineBtn.addEventListener('click', openTiepNhanModal);

    $('#tnPatientFilter').addEventListener('input', (e) => {
      renderTiepNhanBenhNhanSelect(e.target.value);
    });

    $('#tnBacSiId').addEventListener('change', (e) => {
      const opt = e.target.selectedOptions[0];
      if (opt && opt.dataset.khoa) {
        $('#tnKhoaPhongId').value = opt.dataset.khoa;
      }
    });

    $('#tiepNhanForm').addEventListener('submit', async (e) => {
      e.preventDefault();
      if (!state.auth || state.auth.maVaiTro !== 'HANH_CHINH') {
        toast('Chỉ tài khoản Tiếp đón / Hành chính (tiepdon) mới được tiếp nhận ca khám.', 'err');
        closeModal('tiepNhanModal');
        $('#loginUsername').value = 'tiepdon';
        $('#loginPassword').value = 'BenhVien@123';
        openModal('loginModal');
        return;
      }
      const benhNhanId = Number($('#tnBenhNhanId').value);
      if (!benhNhanId) {
        toast('Vui lòng chọn một bệnh nhân hợp lệ.', 'err');
        return;
      }
      try {
        const payload = {
          benhNhanId,
          bacSiId: Number($('#tnBacSiId').value),
          khoaPhongId: Number($('#tnKhoaPhongId').value),
          tienKham: Number($('#tnTienKham').value || 150000),
          trieuChung: $('#tnTrieuChung').value.trim() || null,
        };
        const res = await api('/api/ca-kham', { method: 'POST', body: JSON.stringify(payload) });
        closeModal('tiepNhanModal');
        $('#tnTrieuChung').value = '';
        toast(`Tiếp nhận ca khám thành công: ${res.maCaKham}`, 'ok');
        loadOverview();
        if (state.view === 'encounters') loadClinical();
      } catch (err) {
        toast(err.message, 'err');
      }
    });

    $('#openKeDonBtn').addEventListener('click', async () => {
      if (!state.thuocList.length) {
        try {
          const data = await api('/api/dashboard/kho-thuoc');
          state.thuocList = data.thuocList || [];
          populateThuocSelect();
        } catch {}
      }
      openModal('keDonModal');
    });

    $$('[data-close-modal]').forEach((btn) => btn.addEventListener('click', () => closeModal(btn.dataset.closeModal)));
    $$('.modal-backdrop').forEach((bd) => {
      bd.addEventListener('click', (e) => {
        if (e.target === bd) bd.classList.remove('open');
      });
    });
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') $$('.modal-backdrop.open').forEach((m) => m.classList.remove('open'));
    });

    $$('.demo-chip').forEach((chip) => {
      chip.addEventListener('click', () => {
        $('#loginUsername').value = chip.dataset.demoUser;
        $('#loginPassword').value = 'BenhVien@123';
      });
    });

    $('#loginForm').addEventListener('submit', (e) => {
      e.preventDefault();
      quickLogin($('#loginUsername').value.trim(), $('#loginPassword').value);
    });

    $('#logoutBtn').addEventListener('click', () => {
      saveAuth(null);
      closeModal('loginModal');
      toast('Đã đăng xuất khỏi phiên JWT');
    });

    $('#keDonForm').addEventListener('submit', async (e) => {
      e.preventDefault();
      if (!state.auth) {
        toast('Vui lòng đăng nhập tài khoản Bác sĩ (bacsi.noi) trước khi kê đơn.', 'err');
        closeModal('keDonModal');
        openModal('loginModal');
        return;
      }
      try {
        const payload = {
          caKhamId: Number($('#keDonCaKhamId').value),
          loiDan: $('#keDonLoiDan').value.trim(),
          danhSachThuoc: [{
            thuocId: Number($('#keDonThuocId').value),
            soLuong: Number($('#keDonSoLuong').value),
            lieuDung: $('#keDonLieuDung').value.trim(),
            soNgayDung: Number($('#keDonSoNgay').value),
            cachDung: 'Uống sau ăn',
          }],
        };
        const res = await api('/api/don-thuoc', { method: 'POST', body: JSON.stringify(payload) });
        closeModal('keDonModal');
        toast(`Kê đơn thành công: ${res.maDonThuoc}`, 'ok');
        loadOverview();
      } catch (err) {
        toast(err.message, 'err');
      }
    });
  }

  // ===== INIT =====
  renderAuthUI();
  bindEvents();
  loadOverview();
})();
