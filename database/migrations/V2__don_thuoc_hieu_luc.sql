
CREATE UNIQUE INDEX uq_don_thuoc_ca_kham_hieu_luc
ON don_thuoc (ca_kham_id)
WHERE trang_thai <> 'DA_HUY';
