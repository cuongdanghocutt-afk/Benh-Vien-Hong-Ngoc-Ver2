package com.hospital.controller;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import com.hospital.dto.ApiResponse;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * API đọc dữ liệu tổng hợp cho giao diện điều hành Bệnh Viện Hồng Ngọc Ver2.
 * Dùng JdbcTemplate read-only trực tiếp để không ảnh hưởng giao dịch ghi RBAC.
 */
@RestController
@RequestMapping("/api/dashboard")
public class DashboardController {

	private final JdbcTemplate jdbc;

	public DashboardController(JdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	@GetMapping("/overview")
	public ApiResponse<Map<String, Object>> overview() {
		Long tongBenhNhan = jdbc.queryForObject("SELECT COUNT(*) FROM benh_nhan", Long.class);
		Long tongCaKham = jdbc.queryForObject("SELECT COUNT(*) FROM ca_kham", Long.class);
		Long dangXuLy = jdbc.queryForObject(
				"SELECT COUNT(*) FROM ca_kham WHERE trang_thai IN ('CHO_KHAM', 'DANG_KHAM')",
				Long.class
		);
		Long canChuY = jdbc.queryForObject(
				"""
				SELECT COUNT(*)
				FROM lo_thuoc lt
				JOIN thuoc t ON t.thuoc_id = lt.thuoc_id
				WHERE lt.han_su_dung <= CURRENT_DATE + INTERVAL '60 days'
				   OR lt.so_luong_ton <= t.nguong_canh_bao
				""",
				Long.class
		);
		Long tongDonThuoc = jdbc.queryForObject("SELECT COUNT(*) FROM don_thuoc", Long.class);
		Long donDaXuat = jdbc.queryForObject(
				"SELECT COUNT(*) FROM don_thuoc WHERE trang_thai = 'DA_XUAT'",
				Long.class
		);

		Map<String, Object> revStats = jdbc.queryForMap(
				"""
				SELECT
					COALESCE(SUM(tong_tien), 0) AS tong_doanh_thu,
					COALESCE(SUM(bhyt_chi_tra), 0) AS tong_bhyt,
					COALESCE(SUM(tien_kham + tien_cls + tien_thuoc), 0) AS tong_truoc_bhyt,
					COUNT(*) AS so_hoa_don
				FROM hoa_don
				WHERE trang_thai = 'DA_THANH_TOAN'
				"""
		);

		BigDecimal tongDoanhThu = toDecimal(revStats.get("tong_doanh_thu"));
		BigDecimal tongBhyt = toDecimal(revStats.get("tong_bhyt"));
		BigDecimal tongTruocBhyt = toDecimal(revStats.get("tong_truoc_bhyt"));
		double tyLeBhytPct = tongTruocBhyt.compareTo(BigDecimal.ZERO) > 0
				? tongBhyt.multiply(BigDecimal.valueOf(100))
						.divide(tongTruocBhyt, 1, RoundingMode.HALF_UP)
						.doubleValue()
				: 0.0;
		double tyLeFefoPct = (tongDonThuoc != null && tongDonThuoc > 0 && donDaXuat != null)
				? BigDecimal.valueOf(donDaXuat * 100.0 / tongDonThuoc)
						.setScale(1, RoundingMode.HALF_UP)
						.doubleValue()
				: 0.0;

		List<Map<String, Object>> doanhThuThangDesc = jdbc.queryForList(
				"""
				SELECT
					to_char(thang, 'YYYY-MM') AS thang,
					'T' || to_char(thang, 'MM/YY') AS nhan_thang,
					SUM(so_hoa_don) AS so_hoa_don,
					COALESCE(SUM(tong_doanh_thu), 0) AS tong_doanh_thu,
					COALESCE(SUM(tong_bhyt_chi_tra), 0) AS tong_bhyt_chi_tra
				FROM v_doanh_thu_thang
				GROUP BY thang
				ORDER BY thang DESC
				LIMIT 12
				"""
		);
		List<Map<String, Object>> doanhThuThang = new ArrayList<>(doanhThuThangDesc);
		Collections.reverse(doanhThuThang);

		BigDecimal doanhThuThangGanNhat = BigDecimal.ZERO;
		String nhanThangGanNhat = "--";
		if (!doanhThuThang.isEmpty()) {
			Map<String, Object> latest = doanhThuThang.get(doanhThuThang.size() - 1);
			doanhThuThangGanNhat = toDecimal(latest.get("tong_doanh_thu"));
			nhanThangGanNhat = String.valueOf(latest.get("nhan_thang"));
		}

		List<Map<String, Object>> doanhThuTheoKhoa = jdbc.queryForList(
				"""
				SELECT
					ma_khoa,
					ten_khoa,
					SUM(so_hoa_don) AS so_hoa_don,
					COALESCE(SUM(tong_tien_kham), 0) AS tong_tien_kham,
					COALESCE(SUM(tong_tien_cls), 0) AS tong_tien_cls,
					COALESCE(SUM(tong_tien_thuoc), 0) AS tong_tien_thuoc,
					COALESCE(SUM(tong_bhyt_chi_tra), 0) AS tong_bhyt_chi_tra,
					COALESCE(SUM(tong_doanh_thu), 0) AS tong_doanh_thu
				FROM v_doanh_thu_thang
				GROUP BY ma_khoa, ten_khoa
				ORDER BY tong_doanh_thu DESC
				LIMIT 8
				"""
		);

		List<Map<String, Object>> canhBaoKho = jdbc.queryForList(
				"""
				SELECT
					lt.lo_thuoc_id,
					t.ma_thuoc,
					t.ten_thuoc,
					t.don_vi_tinh,
					t.nguong_canh_bao,
					lt.so_lo,
					to_char(lt.han_su_dung, 'YYYY-MM-DD') AS han_su_dung,
					lt.so_luong_ton,
					CASE
						WHEN lt.han_su_dung < CURRENT_DATE THEN 'HET_HAN'
						WHEN lt.han_su_dung <= CURRENT_DATE + INTERVAL '60 days' THEN 'CAN_HAN'
						WHEN lt.so_luong_ton <= t.nguong_canh_bao THEN 'TON_THAP'
						ELSE 'AN_TOAN'
					END AS muc_canh_bao
				FROM lo_thuoc lt
				JOIN thuoc t ON t.thuoc_id = lt.thuoc_id
				WHERE lt.han_su_dung <= CURRENT_DATE + INTERVAL '60 days'
				   OR lt.so_luong_ton <= t.nguong_canh_bao
				ORDER BY lt.han_su_dung ASC, lt.so_luong_ton ASC
				LIMIT 8
				"""
		);

		List<Map<String, Object>> recentCaKham = jdbc.queryForList(
				"""
				SELECT
					ck.ca_kham_id,
					ck.ma_ca_kham,
					bn.ma_benh_nhan,
					bn.ho_ten AS ten_benh_nhan,
					nv.ho_ten AS ten_bac_si,
					kp.ten_khoa,
					ck.trang_thai,
					ck.trieu_chung,
					ck.chan_doan,
					ck.huong_dieu_tri,
					ck.tien_kham,
					to_char(ck.thoi_gian_kham AT TIME ZONE 'Asia/Ho_Chi_Minh', 'DD/MM/YYYY HH24:MI') AS thoi_gian_kham
				FROM ca_kham ck
				JOIN benh_nhan bn ON bn.benh_nhan_id = ck.benh_nhan_id
				JOIN nhan_vien nv ON nv.nhan_vien_id = ck.bac_si_id
				JOIN khoa_phong kp ON kp.khoa_phong_id = ck.khoa_phong_id
				ORDER BY ck.thoi_gian_kham DESC, ck.ca_kham_id DESC
				LIMIT 10
				"""
		);

		Map<String, Object> kpi = new LinkedHashMap<>();
		kpi.put("tongBenhNhan", tongBenhNhan);
		kpi.put("tongCaKham", tongCaKham);
		kpi.put("dangXuLy", dangXuLy);
		kpi.put("canChuY", canChuY);
		kpi.put("tongDonThuoc", tongDonThuoc);
		kpi.put("donDaXuat", donDaXuat);
		kpi.put("tongDoanhThu", tongDoanhThu);
		kpi.put("doanhThuThangGanNhat", doanhThuThangGanNhat);
		kpi.put("nhanThangGanNhat", nhanThangGanNhat);
		kpi.put("tyLeBhytPct", tyLeBhytPct);
		kpi.put("tyLeFefoPct", tyLeFefoPct);
		kpi.put("soHoaDonDaThanhToan", revStats.get("so_hoa_don"));

		Map<String, Object> data = new LinkedHashMap<>();
		data.put("kpi", kpi);
		data.put("doanhThuThang", doanhThuThang);
		data.put("doanhThuTheoKhoa", doanhThuTheoKhoa);
		data.put("canhBaoKho", canhBaoKho);
		data.put("recentCaKham", recentCaKham);

		return ApiResponse.ok("Dữ liệu tổng quan Bệnh Viện Hồng Ngọc Ver2", data);
	}

	@GetMapping("/ca-kham")
	public ApiResponse<List<Map<String, Object>>> listCaKham(
			@RequestParam(defaultValue = "") String q,
			@RequestParam(defaultValue = "") String trangThai,
			@RequestParam(defaultValue = "30") int limit
	) {
		int safeLimit = Math.min(Math.max(limit, 1), 100);
		StringBuilder sql = new StringBuilder(
				"""
				SELECT
					ck.ca_kham_id,
					ck.ma_ca_kham,
					bn.ma_benh_nhan,
					bn.ho_ten AS ten_benh_nhan,
					nv.ho_ten AS ten_bac_si,
					kp.ten_khoa,
					ck.trang_thai,
					ck.trieu_chung,
					ck.chan_doan,
					ck.huong_dieu_tri,
					ck.tien_kham,
					to_char(ck.thoi_gian_kham AT TIME ZONE 'Asia/Ho_Chi_Minh', 'DD/MM/YYYY HH24:MI') AS thoi_gian_kham
				FROM ca_kham ck
				JOIN benh_nhan bn ON bn.benh_nhan_id = ck.benh_nhan_id
				JOIN nhan_vien nv ON nv.nhan_vien_id = ck.bac_si_id
				JOIN khoa_phong kp ON kp.khoa_phong_id = ck.khoa_phong_id
				WHERE 1 = 1
				"""
		);
		List<Object> params = new ArrayList<>();
		if (!q.isBlank()) {
			String like = "%" + q.trim().toLowerCase() + "%";
			sql.append(" AND (LOWER(ck.ma_ca_kham) LIKE ? OR LOWER(bn.ho_ten) LIKE ? OR LOWER(nv.ho_ten) LIKE ? OR LOWER(kp.ten_khoa) LIKE ?)");
			params.add(like);
			params.add(like);
			params.add(like);
			params.add(like);
		}
		if (!trangThai.isBlank() && !"ALL".equalsIgnoreCase(trangThai)) {
			sql.append(" AND ck.trang_thai = ?");
			params.add(trangThai.trim().toUpperCase());
		}
		sql.append(" ORDER BY ck.thoi_gian_kham DESC, ck.ca_kham_id DESC LIMIT ?");
		params.add(safeLimit);

		return ApiResponse.ok("Danh sách ca khám", jdbc.queryForList(sql.toString(), params.toArray()));
	}

	@GetMapping("/don-thuoc")
	public ApiResponse<List<Map<String, Object>>> listDonThuoc(
			@RequestParam(defaultValue = "") String q,
			@RequestParam(defaultValue = "") String trangThai,
			@RequestParam(defaultValue = "30") int limit
	) {
		int safeLimit = Math.min(Math.max(limit, 1), 100);
		StringBuilder sql = new StringBuilder(
				"""
				SELECT
					dt.don_thuoc_id,
					dt.ma_don_thuoc,
					ck.ca_kham_id,
					ck.ma_ca_kham,
					bn.ho_ten AS ten_benh_nhan,
					kp.ten_khoa,
					nv.ho_ten AS ten_bac_si,
					dt.trang_thai,
					dt.loi_dan,
					to_char(dt.ngay_ke AT TIME ZONE 'Asia/Ho_Chi_Minh', 'DD/MM/YYYY HH24:MI') AS ngay_ke,
					(SELECT COUNT(*) FROM chi_tiet_don_thuoc ct WHERE ct.don_thuoc_id = dt.don_thuoc_id) AS so_loai_thuoc
				FROM don_thuoc dt
				JOIN ca_kham ck ON ck.ca_kham_id = dt.ca_kham_id
				JOIN benh_nhan bn ON bn.benh_nhan_id = ck.benh_nhan_id
				JOIN khoa_phong kp ON kp.khoa_phong_id = ck.khoa_phong_id
				JOIN nhan_vien nv ON nv.nhan_vien_id = dt.bac_si_id
				WHERE 1 = 1
				"""
		);
		List<Object> params = new ArrayList<>();
		if (!q.isBlank()) {
			String like = "%" + q.trim().toLowerCase() + "%";
			sql.append(" AND (LOWER(dt.ma_don_thuoc) LIKE ? OR LOWER(ck.ma_ca_kham) LIKE ? OR LOWER(bn.ho_ten) LIKE ? OR LOWER(nv.ho_ten) LIKE ?)");
			params.add(like);
			params.add(like);
			params.add(like);
			params.add(like);
		}
		if (!trangThai.isBlank() && !"ALL".equalsIgnoreCase(trangThai)) {
			sql.append(" AND dt.trang_thai = ?");
			params.add(trangThai.trim().toUpperCase());
		}
		sql.append(" ORDER BY dt.ngay_ke DESC, dt.don_thuoc_id DESC LIMIT ?");
		params.add(safeLimit);

		return ApiResponse.ok("Danh sách đơn thuốc", jdbc.queryForList(sql.toString(), params.toArray()));
	}

	@GetMapping("/benh-nhan")
	public ApiResponse<List<Map<String, Object>>> listBenhNhan(
			@RequestParam(defaultValue = "") String q,
			@RequestParam(defaultValue = "30") int limit
	) {
		int safeLimit = Math.min(Math.max(limit, 1), 100);
		StringBuilder sql = new StringBuilder(
				"""
				SELECT
					bn.benh_nhan_id,
					bn.ma_benh_nhan,
					bn.ho_ten,
					to_char(bn.ngay_sinh, 'DD/MM/YYYY') AS ngay_sinh,
					bn.gioi_tinh,
					bn.so_dien_thoai,
					bn.dia_chi,
					tb.ma_bhyt,
					tb.muc_huong,
					to_char(tb.den_ngay, 'DD/MM/YYYY') AS bhyt_den_ngay,
					CASE
						WHEN tb.ma_bhyt IS NULL THEN 'KHONG_BHYT'
						WHEN tb.den_ngay < CURRENT_DATE THEN 'HET_HAN'
						ELSE 'CON_HAN'
					END AS trang_thai_bhyt,
					(SELECT COUNT(*) FROM ca_kham ck WHERE ck.benh_nhan_id = bn.benh_nhan_id) AS so_ca_kham
				FROM benh_nhan bn
				LEFT JOIN LATERAL (
					SELECT ma_bhyt, muc_huong, den_ngay
					FROM the_bhyt
					WHERE benh_nhan_id = bn.benh_nhan_id AND is_active = TRUE
					ORDER BY den_ngay DESC
					LIMIT 1
				) tb ON TRUE
				WHERE 1 = 1
				"""
		);
		List<Object> params = new ArrayList<>();
		if (!q.isBlank()) {
			String like = "%" + q.trim().toLowerCase() + "%";
			sql.append(" AND (LOWER(bn.ma_benh_nhan) LIKE ? OR LOWER(bn.ho_ten) LIKE ? OR COALESCE(bn.so_dien_thoai, '') LIKE ?)");
			params.add(like);
			params.add(like);
			params.add(like);
		}
		sql.append(" ORDER BY bn.benh_nhan_id ASC LIMIT ?");
		params.add(safeLimit);

		return ApiResponse.ok("Danh sách bệnh nhân", jdbc.queryForList(sql.toString(), params.toArray()));
	}

	@GetMapping("/kho-thuoc")
	public ApiResponse<Map<String, Object>> listKhoThuoc(
			@RequestParam(defaultValue = "") String q,
			@RequestParam(defaultValue = "ALL") String filter
	) {
		StringBuilder sql = new StringBuilder(
				"""
				SELECT
					lt.lo_thuoc_id,
					t.thuoc_id,
					t.ma_thuoc,
					t.ten_thuoc,
					t.hoat_chat,
					t.don_vi_tinh,
					t.gia_ban,
					t.nguong_canh_bao,
					t.thuoc_bhyt,
					lt.so_lo,
					to_char(lt.ngay_san_xuat, 'DD/MM/YYYY') AS ngay_san_xuat,
					to_char(lt.han_su_dung, 'DD/MM/YYYY') AS han_su_dung,
					lt.so_luong_ton,
					CASE
						WHEN lt.han_su_dung < CURRENT_DATE THEN 'HET_HAN'
						WHEN lt.han_su_dung <= CURRENT_DATE + INTERVAL '60 days' THEN 'CAN_HAN'
						WHEN lt.so_luong_ton <= t.nguong_canh_bao THEN 'TON_THAP'
						ELSE 'AN_TOAN'
					END AS muc_canh_bao
				FROM lo_thuoc lt
				JOIN thuoc t ON t.thuoc_id = lt.thuoc_id
				WHERE 1 = 1
				"""
		);
		List<Object> params = new ArrayList<>();
		if (!q.isBlank()) {
			String like = "%" + q.trim().toLowerCase() + "%";
			sql.append(" AND (LOWER(t.ma_thuoc) LIKE ? OR LOWER(t.ten_thuoc) LIKE ? OR LOWER(lt.so_lo) LIKE ?)");
			params.add(like);
			params.add(like);
			params.add(like);
		}
		if ("LOW".equalsIgnoreCase(filter)) {
			sql.append(" AND lt.so_luong_ton <= t.nguong_canh_bao AND lt.han_su_dung >= CURRENT_DATE");
		} else if ("EXPIRED".equalsIgnoreCase(filter)) {
			sql.append(" AND lt.han_su_dung <= CURRENT_DATE + INTERVAL '60 days'");
		} else if ("SAFE".equalsIgnoreCase(filter)) {
			sql.append(" AND lt.han_su_dung > CURRENT_DATE + INTERVAL '60 days' AND lt.so_luong_ton > t.nguong_canh_bao");
		}
		sql.append(" ORDER BY lt.han_su_dung ASC, lt.so_luong_ton ASC");

		List<Map<String, Object>> lots = jdbc.queryForList(sql.toString(), params.toArray());
		Map<String, Object> summary = jdbc.queryForMap(
				"""
				SELECT
					COUNT(*) AS tong_lo,
					COALESCE(SUM(lt.so_luong_ton), 0) AS tong_ton,
					COUNT(*) FILTER (WHERE lt.han_su_dung < CURRENT_DATE) AS lo_het_han,
					COUNT(*) FILTER (WHERE lt.han_su_dung >= CURRENT_DATE AND lt.han_su_dung <= CURRENT_DATE + INTERVAL '60 days') AS lo_can_han,
					COUNT(*) FILTER (WHERE lt.so_luong_ton <= t.nguong_canh_bao AND lt.han_su_dung >= CURRENT_DATE) AS lo_ton_thap
				FROM lo_thuoc lt
				JOIN thuoc t ON t.thuoc_id = lt.thuoc_id
				"""
		);
		List<Map<String, Object>> thuocList = jdbc.queryForList(
				"""
				SELECT thuoc_id, ma_thuoc, ten_thuoc, don_vi_tinh, gia_ban, nguong_canh_bao
				FROM thuoc
				WHERE is_active = TRUE
				ORDER BY ma_thuoc ASC
				"""
		);

		Map<String, Object> payload = new LinkedHashMap<>();
		payload.put("summary", summary);
		payload.put("lots", lots);
		payload.put("thuocList", thuocList);
		return ApiResponse.ok("Danh sách kho thuốc FEFO", payload);
	}

	@GetMapping("/hoa-don")
	public ApiResponse<List<Map<String, Object>>> listHoaDon(
			@RequestParam(defaultValue = "") String q,
			@RequestParam(defaultValue = "") String trangThai,
			@RequestParam(defaultValue = "30") int limit
	) {
		int safeLimit = Math.min(Math.max(limit, 1), 100);
		StringBuilder sql = new StringBuilder(
				"""
				SELECT
					hd.hoa_don_id,
					hd.ma_hoa_don,
					ck.ma_ca_kham,
					bn.ho_ten AS ten_benh_nhan,
					kp.ten_khoa,
					hd.tien_kham,
					hd.tien_cls,
					hd.tien_thuoc,
					hd.bhyt_chi_tra,
					hd.tong_tien,
					hd.trang_thai,
					to_char(COALESCE(hd.ngay_thanh_toan, hd.ngay_lap) AT TIME ZONE 'Asia/Ho_Chi_Minh', 'DD/MM/YYYY HH24:MI') AS thoi_gian
				FROM hoa_don hd
				JOIN ca_kham ck ON ck.ca_kham_id = hd.ca_kham_id
				JOIN benh_nhan bn ON bn.benh_nhan_id = ck.benh_nhan_id
				JOIN khoa_phong kp ON kp.khoa_phong_id = ck.khoa_phong_id
				WHERE 1 = 1
				"""
		);
		List<Object> params = new ArrayList<>();
		if (!q.isBlank()) {
			String like = "%" + q.trim().toLowerCase() + "%";
			sql.append(" AND (LOWER(hd.ma_hoa_don) LIKE ? OR LOWER(ck.ma_ca_kham) LIKE ? OR LOWER(bn.ho_ten) LIKE ? OR LOWER(kp.ten_khoa) LIKE ?)");
			params.add(like);
			params.add(like);
			params.add(like);
			params.add(like);
		}
		if (!trangThai.isBlank() && !"ALL".equalsIgnoreCase(trangThai)) {
			sql.append(" AND hd.trang_thai = ?");
			params.add(trangThai.trim().toUpperCase());
		}
		sql.append(" ORDER BY COALESCE(hd.ngay_thanh_toan, hd.ngay_lap) DESC, hd.hoa_don_id DESC LIMIT ?");
		params.add(safeLimit);

		return ApiResponse.ok("Danh sách hóa đơn", jdbc.queryForList(sql.toString(), params.toArray()));
	}

	@GetMapping("/tiep-nhan-options")
	public ApiResponse<Map<String, Object>> tiepNhanOptions() {
		List<Map<String, Object>> benhNhanList = jdbc.queryForList(
				"""
				SELECT
					benh_nhan_id,
					ma_benh_nhan,
					ho_ten,
					so_dien_thoai,
					to_char(ngay_sinh, 'DD/MM/YYYY') AS ngay_sinh
				FROM benh_nhan
				ORDER BY benh_nhan_id ASC
				LIMIT 500
				"""
		);
		List<Map<String, Object>> bacSiList = jdbc.queryForList(
				"""
				SELECT
					nv.nhan_vien_id,
					nv.ma_nhan_vien,
					nv.ho_ten,
					nv.khoa_phong_id,
					kp.ten_khoa
				FROM nhan_vien nv
				JOIN tai_khoan tk ON tk.nhan_vien_id = nv.nhan_vien_id
				JOIN vai_tro vt ON vt.vai_tro_id = tk.vai_tro_id
				LEFT JOIN khoa_phong kp ON kp.khoa_phong_id = nv.khoa_phong_id
				WHERE nv.is_active = TRUE
				  AND tk.is_active = TRUE
				  AND vt.ma_vai_tro = 'BAC_SI'
				ORDER BY nv.nhan_vien_id ASC
				"""
		);
		List<Map<String, Object>> khoaPhongList = jdbc.queryForList(
				"""
				SELECT khoa_phong_id, ma_khoa, ten_khoa
				FROM khoa_phong
				WHERE is_active = TRUE
				ORDER BY khoa_phong_id ASC
				"""
		);

		Map<String, Object> payload = new LinkedHashMap<>();
		payload.put("benhNhanList", benhNhanList);
		payload.put("bacSiList", bacSiList);
		payload.put("khoaPhongList", khoaPhongList);
		return ApiResponse.ok("Danh mục tiếp nhận ca khám", payload);
	}

	private BigDecimal toDecimal(Object value) {
		if (value == null) {
			return BigDecimal.ZERO;
		}
		if (value instanceof BigDecimal bd) {
			return bd;
		}
		return new BigDecimal(value.toString());
	}
}
