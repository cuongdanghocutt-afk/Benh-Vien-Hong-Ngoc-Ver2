package com.hospital.dto;

import java.math.BigDecimal;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;

public record TaoCaKhamRequest(
		@Schema(description = "ID bệnh nhân", example = "1")
		@NotNull(message = "Bệnh nhân không được để trống")
		Long benhNhanId,

		@Schema(description = "ID bác sĩ phụ trách", example = "2")
		@NotNull(message = "Bác sĩ phụ trách không được để trống")
		Long bacSiId,

		@Schema(description = "ID khoa/phòng khám", example = "2")
		@NotNull(message = "Khoa/phòng khám không được để trống")
		Long khoaPhongId,

		@Schema(description = "Tiền khám dự kiến (mặc định 150000)", example = "150000")
		@DecimalMin(value = "0", message = "Tiền khám không được âm")
		BigDecimal tienKham,

		@Schema(description = "Triệu chứng ban đầu khi tiếp nhận", example = "Sốt nhẹ 38°C, ho khan 2 ngày")
		String trieuChung
) {
}
