-- =========================================================================
-- PHẦN 1: KHỞI TẠO CƠ SỞ DỮ LIỆU & CẤU TRÚC BẢNG THÔ
-- =========================================================================
CREATE DATABASE QuanLyCuaHang;
GO
USE QuanLyCuaHang;
GO

CREATE TABLE KHACHHANG (
    MaKH VARCHAR(20),
    HoTen NVARCHAR(100),
    DiaChi NVARCHAR(200),
    DienThoai VARCHAR(15),
    DoanhSo DECIMAL(18, 2)
);

CREATE TABLE NHANVIEN (
    MaNV VARCHAR(20),
    HoTen NVARCHAR(100),
    NgaySinh DATE,
    DienThoai VARCHAR(15),
    Luong DECIMAL(18, 2)
);

CREATE TABLE SANPHAM (
    MaSP VARCHAR(20),
    TenSP NVARCHAR(100),
    DonViTinh NVARCHAR(30),
    Gia DECIMAL(18, 2)
);

CREATE TABLE HOADON (
    SoHD VARCHAR(20),
    NgayHD DATE,
    TongGiaTri DECIMAL(18, 2),
    MaKH VARCHAR(20),
    MaNV VARCHAR(20)
);

CREATE TABLE CHITIET_HD (
    SoHD VARCHAR(20),
    MaSP VARCHAR(20),
    SoLuong INT,
    DonGiaBan DECIMAL(18, 2)
);
GO

-- =========================================================================
-- PHẦN 2: THIẾT LẬP RÀNG BUỘC KHÓA CHÍNH, KHÓA NGOẠI & ĐIỀU KIỆN
-- =========================================================================
ALTER TABLE KHACHHANG ALTER COLUMN MaKH VARCHAR(20) NOT NULL;
ALTER TABLE NHANVIEN ALTER COLUMN MaNV VARCHAR(20) NOT NULL;
ALTER TABLE SANPHAM ALTER COLUMN MaSP VARCHAR(20) NOT NULL;
ALTER TABLE HOADON ALTER COLUMN SoHD VARCHAR(20) NOT NULL;
ALTER TABLE CHITIET_HD ALTER COLUMN SoHD VARCHAR(20) NOT NULL;
ALTER TABLE CHITIET_HD ALTER COLUMN MaSP VARCHAR(20) NOT NULL;
GO

ALTER TABLE KHACHHANG ADD 
    CONSTRAINT PK_KHACHHANG PRIMARY KEY (MaKH),
    CONSTRAINT UQ_KHACHHANG_SĐT UNIQUE (DienThoai),
    CONSTRAINT DF_KHACHHANG_DoanhSo DEFAULT 0 FOR DoanhSo,
    CONSTRAINT CHK_KHACHHANG_DoanhSo CHECK (DoanhSo >= 0);

ALTER TABLE NHANVIEN ADD 
    CONSTRAINT PK_NHANVIEN PRIMARY KEY (MaNV),
    CONSTRAINT UQ_NHANVIEN_SĐT UNIQUE (DienThoai),
    CONSTRAINT CHK_NHANVIEN_Luong CHECK (Luong >= 0);

ALTER TABLE SANPHAM ADD 
    CONSTRAINT PK_SANPHAM PRIMARY KEY (MaSP),
    CONSTRAINT CHK_SANPHAM_Gia CHECK (Gia >= 0);

ALTER TABLE HOADON ADD 
    CONSTRAINT PK_HOADON PRIMARY KEY (SoHD),
    CONSTRAINT DF_HOADON_NgayHD DEFAULT GETDATE() FOR NgayHD,
    CONSTRAINT DF_HOADON_TongGiaTri DEFAULT 0 FOR TongGiaTri,
    CONSTRAINT CHK_HOADON_TongGiaTri CHECK (TongGiaTri >= 0),
    CONSTRAINT FK_HOADON_KHACHHANG FOREIGN KEY (MaKH) REFERENCES KHACHHANG(MaKH),
    CONSTRAINT FK_HOADON_NHANVIEN FOREIGN KEY (MaNV) REFERENCES NHANVIEN(MaNV);

ALTER TABLE CHITIET_HD ADD 
    CONSTRAINT PK_CHITIET_HD PRIMARY KEY (SoHD, MaSP),
    CONSTRAINT CHK_CHITIET_HD_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CHK_CHITIET_HD_DonGiaBan CHECK (DonGiaBan >= 0),
    CONSTRAINT FK_CHITIET_HD_HOADON FOREIGN KEY (SoHD) REFERENCES HOADON(SoHD),
    CONSTRAINT FK_CHITIET_HD_SANPHAM FOREIGN KEY (MaSP) REFERENCES SANPHAM(MaSP);
GO

-- =========================================================================
-- PHẦN 3: CÀI ĐẶT TRIGGER CHỐT GIÁ LỊCH SỬ & TÍNH DOANH THU TỰ ĐỘNG
-- =========================================================================
CREATE TRIGGER trg_InsertChiTietHD
ON CHITIET_HD
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO CHITIET_HD (SoHD, MaSP, SoLuong, DonGiaBan)
    SELECT i.SoHD, i.MaSP, i.SoLuong, sp.Gia
    FROM inserted i
    JOIN SANPHAM sp ON i.MaSP = sp.MaSP;
    
    UPDATE HOADON
    SET TongGiaTri = ISNULL((
        SELECT SUM(SoLuong * DonGiaBan)
        FROM CHITIET_HD
        WHERE CHITIET_HD.SoHD = HOADON.SoHD
    ), 0)
    WHERE SoHD IN (SELECT DISTINCT SoHD FROM inserted);
    
    UPDATE KHACHHANG
    SET DoanhSo = ISNULL((
        SELECT SUM(TongGiaTri)
        FROM HOADON
        WHERE HOADON.MaKH = KHACHHANG.MaKH
    ), 0)
    WHERE MaKH IN (SELECT MaKH FROM KHACHHANG);
END;
GO

-- =========================================================================
-- PHẦN 4: CHÈN DỮ LIỆU MẪU HỢP LỆ (DML)
-- =========================================================================
INSERT INTO KHACHHANG (MaKH, HoTen, DiaChi, DienThoai) VALUES
('KH001', N'Lê Minh Hoàng', N'Thủ Đức, TP. Hồ Chí Minh', '0912345678'),
('KH002', N'Nguyễn Thùy Dương', N'Quận 1, TP. Hồ Chí Minh', '0987654321'),
('KH003', N'Phạm Quốc Bảo', N'Bình Chánh, TP. Hồ Chí Minh', '0905112233');

INSERT INTO NHANVIEN (MaNV, HoTen, NgaySinh, DienThoai, Luong) VALUES
('NV001', N'Trần Thanh Tùng', '1995-05-12', '0944888888', 12000000),
('NV002', N'Đặng Mỹ Linh', '1998-09-20', '0933777777', 10500000);

INSERT INTO SANPHAM (MaSP, TenSP, DonViTinh, Gia) VALUES
('SP001', N'Sữa tươi Vinamilk 1L', N'Hộp', 32000),
('SP002', N'Gạo Tám Thơm 5kg', N'Túi', 145000),
('SP003', N'Dầu ăn Tường An 1L', N'Chai', 48000);

INSERT INTO HOADON (SoHD, NgayHD, MaKH, MaNV) VALUES
('HD001', '2026-11-01', 'KH001', 'NV001'),
('HD002', '2026-11-02', 'KH002', 'NV001'),
('HD003', '2026-11-03', 'KH001', 'NV002');
GO

INSERT INTO CHITIET_HD (SoHD, MaSP, SoLuong, DonGiaBan) VALUES
('HD001', 'SP001', 2, 0),
('HD001', 'SP002', 1, 0),
('HD002', 'SP003', 3, 0),
('HD003', 'SP002', 4, 0);
GO

-- =========================================================================
-- PHẦN 5: CÁC CÂU LỆNH TRUY VẤN KHAI THÁC & KIỂM THỬ (DQL)
-- =========================================================================
SELECT * FROM HOADON;
SELECT * FROM KHACHHANG;

SELECT
    hd.SoHD,
    hd.NgayHD,
    kh.HoTen AS TenKhachHang,
    nv.HoTen AS TenNhanVien,
    hd.TongGiaTri
FROM HOADON hd
JOIN KHACHHANG kh ON hd.MaKH = kh.MaKH
JOIN NHANVIEN nv ON hd.MaNV = nv.MaNV;

SELECT
    ct.MaSP,
    sp.TenSP,
    SUM(ct.SoLuong) AS TongSoLuongBan
FROM CHITIET_HD ct
JOIN SANPHAM sp ON ct.MaSP = sp.MaSP
GROUP BY ct.MaSP, sp.TenSP
HAVING SUM(ct.SoLuong) > 2;

SELECT MaSP, TenSP, DonViTinh, Gia
FROM SANPHAM
WHERE MaSP = (
    SELECT TOP 1 MaSP
    FROM CHITIET_HD
    GROUP BY MaSP
    ORDER BY SUM(SoLuong) DESC
);

SELECT hd.SoHD, hd.NgayHD, hd.MaKH, hd.MaNV
FROM HOADON hd
WHERE NOT EXISTS (
    SELECT 1
    FROM CHITIET_HD ct
    WHERE ct.SoHD = hd.SoHD
);
GO
