-- ============================================================
--  SCRIPT KHỞI TẠO SQL LOGIN CHO NODE.JS SERVER
--  Chạy file này trong SSMS (kết nối vào MSI\SQLEXPRESS)
--  Chỉ cần chạy MỘT LẦN
-- ============================================================

USE master;
GO

-- Bật chế độ xác thực hỗn hợp (SQL + Windows Auth)
EXEC xp_instance_regwrite
    N'HKEY_LOCAL_MACHINE',
    N'Software\Microsoft\MSSQLServer\MSSQLServer',
    N'LoginMode',
    REG_DWORD,
    2;
GO

-- Tạo SQL Login cho ứng dụng Node.js
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'viettel_app')
BEGIN
    CREATE LOGIN viettel_app
        WITH PASSWORD   = 'Viettel@2026!',
             CHECK_POLICY = OFF,
             CHECK_EXPIRATION = OFF;
    PRINT N'✅ Đã tạo login: viettel_app';
END
ELSE
    PRINT N'⚠️  Login viettel_app đã tồn tại.';
GO

-- Gán quyền truy cập vào database HeThongBanHangViettel
USE HeThongBanHangViettel;
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'viettel_app')
BEGIN
    CREATE USER viettel_app FOR LOGIN viettel_app;
    PRINT N'✅ Đã tạo user trong database.';
END
GO

-- Cấp quyền đọc + ghi (db_datareader + db_datawriter)
ALTER ROLE db_datareader ADD MEMBER viettel_app;
ALTER ROLE db_datawriter ADD MEMBER viettel_app;
GO

PRINT N'';
PRINT N'✅ HOÀN THÀNH!';
PRINT N'';
PRINT N'⚠️  Bước tiếp theo: Khởi động lại SQL Server (SQLEXPRESS)';
PRINT N'   Vào Services → SQL Server (SQLEXPRESS) → Restart';
PRINT N'';
PRINT N'   Sau khi restart, server Node.js sẽ kết nối tự động.';
GO

-- ============================================================
--  CẬP NHẬT ẢNH SẢN PHẨM CAMERA
--  Chạy phần này sau khi đã thêm sản phẩm vào bảng SanPham
-- ============================================================
USE HeThongBanHangViettel;
GO

-- Cập nhật ảnh cho sản phẩm VT_H2C
UPDATE SanPham
SET AnhDaiDien = '/images/Camera viettel h2c.jpg'
WHERE MaSanPham_SKU = 'VT_H2C';
GO

-- Xem lại toàn bộ sản phẩm Camera sau khi cập nhật
SELECT
    MaSanPham,
    MaSanPham_SKU,
    TenSanPham,
    GiaBan,
    GiaKhuyenMai,
    AnhDaiDien,
    TrangThai
FROM SanPham
WHERE MaDanhMuc = 3
ORDER BY MaSanPham;
GO
