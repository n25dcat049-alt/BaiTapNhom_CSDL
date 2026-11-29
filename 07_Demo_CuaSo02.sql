USE QuanLyCuaHang;
GO

-- =========================================================================
-- KỊCH BẢN 1: DEMO TREO LỆNH CHỜ ĐỌC - GHI (LOCK & WAIT)
-- =========================================================================
-- [BƯỚC 1.2] Sau khi Cửa sổ 1 chạy Bước 1.1, bôi đen đoạn này (Sẽ bị treo xoay vòng):
BEGIN TRAN;
SELECT MaSP, TenSP, Gia FROM SANPHAM WHERE MaSP = 'SP001';
COMMIT TRAN;


-- =========================================================================
-- KỊCH BẢN 2: DEMO ÉP LỖI DEADLOCK VÒNG CHÉO (MSG 1205)
-- =========================================================================
-- [NHỊP 2] Sau khi Cửa sổ 1 chạy Nhịp 1, bôi đen đoạn này để khóa dòng KH001:
BEGIN TRAN;
UPDATE KHACHHANG SET DiaChi = N'Quận 7, TP. HCM' WHERE MaKH = 'KH001';

-- [NHỊP 4] Sau khi Cửa sổ 1 bị treo ở Nhịp 3, bôi đen dòng dưới để kích hoạt Deadlock:
UPDATE SANPHAM SET Gia = 38000 WHERE MaSP = 'SP001';

-- [DỌN DẸP] Bôi đen chạy dòng dưới nếu Cửa sổ 2 là bên sống sót sau Deadlock:
COMMIT TRAN;
