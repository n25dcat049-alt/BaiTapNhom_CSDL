USE QuanLyCuaHang;
GO

-- =========================================================================
-- BƯỚC CHUẨN BỊ: TẮT RCSI ĐỂ KÍCH HOẠT CƠ CHẾ KHÓA TRUYỀN THỐNG
-- (Chỉ cần bôi đen và chạy đoạn này 1 lần duy nhất trước khi bắt đầu demo)
-- =========================================================================
/*
USE master;
GO
ALTER DATABASE QuanLyCuaHang SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO
ALTER DATABASE QuanLyCuaHang SET READ_COMMITTED_SNAPSHOT OFF;
GO
ALTER DATABASE QuanLyCuaHang SET MULTI_USER;
GO
USE QuanLyCuaHang;
GO
*/

-- =========================================================================
-- KỊCH BẢN 1: DEMO TREO LỆNH CHỜ ĐỌC - GHI (LOCK & WAIT)
-- =========================================================================
-- [BƯỚC 1.1] Bôi đen và chạy lệnh này để khóa độc quyền SP001 (Không COMMIT):
BEGIN TRAN;
UPDATE SANPHAM SET Gia = 35000 WHERE MaSP = 'SP001';

-- [BƯỚC 1.3] Sau khi thấy Cửa sổ 2 bị treo, bôi đen dòng dưới để mở khóa:
ROLLBACK TRAN;


-- =========================================================================
-- KỊCH BẢN 2: DEMO ÉP LỖI DEADLOCK VÒNG CHÉO (MSG 1205)
-- =========================================================================
-- [NHỊP 1] Bôi đen và chạy lệnh này để khóa dòng SP001:
BEGIN TRAN;
UPDATE SANPHAM SET Gia = 36000 WHERE MaSP = 'SP001';

-- [NHỊP 3] Sau khi Cửa sổ 2 chạy xong Nhịp 2, bôi đen dòng dưới (Cửa sổ 1 sẽ bị treo):
UPDATE KHACHHANG SET DiaChi = N'Quận 2, TP. HCM' WHERE MaKH = 'KH001';

-- [DỌN DẸP] Bôi đen chạy dòng dưới nếu Cửa sổ 1 là bên sống sót sau Deadlock:
COMMIT TRAN;
