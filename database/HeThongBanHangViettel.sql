-- ============================================================
--  HỆ THỐNG BÁN HÀNG VIETTEL TELECOM
--  Database: HeThongBanHangViettel
--  Ngày tạo: 11/03/2026
-- ============================================================

USE HeThongBanHangViettel;
GO

-- ============================================================
-- 1. BẢNG: VaiTro (Vai trò người dùng)
-- ============================================================
CREATE TABLE VaiTro (
    MaVaiTro    INT           PRIMARY KEY IDENTITY(1,1),
    TenVaiTro   NVARCHAR(50)  NOT NULL,       -- 'Admin', 'KhachHang', 'NhanVien'
    MoTa        NVARCHAR(200) NULL
);
GO

-- ============================================================
-- 2. BẢNG: NguoiDung (Tài khoản người dùng)
-- ============================================================
CREATE TABLE NguoiDung (
    MaNguoiDung     INT            PRIMARY KEY IDENTITY(1,1),
    MaVaiTro        INT            NOT NULL DEFAULT 2,    -- Mặc định KhachHang
    HoTen           NVARCHAR(100)  NOT NULL,
    SoDienThoai     VARCHAR(15)    NOT NULL UNIQUE,
    Email           VARCHAR(150)   NULL UNIQUE,
    MatKhau         VARCHAR(256)   NOT NULL,              -- Lưu dạng hash (bcrypt/SHA-256)
    DiaChi          NVARCHAR(300)  NULL,
    TinhThanh       NVARCHAR(100)  NULL,
    AnhDaiDien      VARCHAR(500)   NULL,
    NgayTao         DATETIME       NOT NULL DEFAULT GETDATE(),
    NgayCapNhat     DATETIME       NULL,
    LanDangNhapCuoi DATETIME       NULL,
    TrangThai       TINYINT        NOT NULL DEFAULT 1,    -- 1:Hoạt động, 0:Khóa
    CONSTRAINT FK_NguoiDung_VaiTro FOREIGN KEY (MaVaiTro) REFERENCES VaiTro(MaVaiTro)
);
GO

-- ============================================================
-- 3. BẢNG: LoaiDichVu (Danh mục dịch vụ)
-- ============================================================
CREATE TABLE LoaiDichVu (
    MaLoaiDichVu    INT            PRIMARY KEY IDENTITY(1,1),
    TenLoaiDichVu   NVARCHAR(100)  NOT NULL,   -- Internet, TV360, Camera, Combo
    MoTa            NVARCHAR(500)  NULL,
    BieuTuong       VARCHAR(100)   NULL,        -- icon class (fa-wifi, fa-tv, ...)
    ThuTuHienThi    INT            NOT NULL DEFAULT 0,
    TrangThai       TINYINT        NOT NULL DEFAULT 1
);
GO

-- ============================================================
-- 4. BẢNG: PhanLoaiGoi (Phân loại nhóm gói)
-- ============================================================
CREATE TABLE PhanLoaiGoi (
    MaPhanLoai  INT           PRIMARY KEY IDENTITY(1,1),
    TenPhanLoai NVARCHAR(100) NOT NULL,   -- 'Ho gia dinh', 'Doanh nghiep', 'Combo'
    MoTa        NVARCHAR(300) NULL
);
GO

-- ============================================================
-- 5. BẢNG: GoiCuoc (Gói cước dịch vụ)
-- ============================================================
CREATE TABLE GoiCuoc (
    MaGoi           INT            PRIMARY KEY IDENTITY(1,1),
    MaLoaiDichVu    INT            NOT NULL,
    MaPhanLoai      INT            NOT NULL,
    MaGoi_Code      VARCHAR(30)    NOT NULL UNIQUE,   -- F30, F100, F200, G1000, BIZ100, COMBO1...
    TenGoi          NVARCHAR(150)  NOT NULL,
    LoaiGoi         NVARCHAR(50)   NULL,               -- Cơ bản, Tiêu chuẩn, Nâng cao, Gigabit...
    GiaThang        DECIMAL(12,0)  NOT NULL,           -- Giá/tháng (VNĐ)
    GiaKhuyenMai    DECIMAL(12,0)  NULL,               -- Giá ưu đãi nếu có
    TocDoTaiXuong   INT            NULL,               -- Mbps
    TocDoTaiLen     INT            NULL,               -- Mbps
    SoIPTinh        INT            NULL DEFAULT 0,
    SLAPercent      DECIMAL(5,2)   NULL,               -- VD: 99.99
    MoTaNgan        NVARCHAR(300)  NULL,
    NoiBat          BIT            NOT NULL DEFAULT 0, -- Gói HOT/BEST
    NhanHieu        NVARCHAR(50)   NULL,               -- 'HOT', 'PHO BIEN', 'BEST SELLER'...
    ThuTuHienThi    INT            NOT NULL DEFAULT 0,
    NgayBatDau      DATE           NULL,
    NgayKetThuc     DATE           NULL,
    TrangThai       TINYINT        NOT NULL DEFAULT 1,  -- 1:Đang bán, 0:Ngừng
    CONSTRAINT FK_GoiCuoc_LoaiDichVu FOREIGN KEY (MaLoaiDichVu) REFERENCES LoaiDichVu(MaLoaiDichVu),
    CONSTRAINT FK_GoiCuoc_PhanLoai   FOREIGN KEY (MaPhanLoai)   REFERENCES PhanLoaiGoi(MaPhanLoai)
);
GO

-- ============================================================
-- 6. BẢNG: TinhNangGoi (Tính năng chi tiết của từng gói cước)
-- ============================================================
CREATE TABLE TinhNangGoi (
    MaTinhNang  INT            PRIMARY KEY IDENTITY(1,1),
    MaGoi       INT            NOT NULL,
    NoiDung     NVARCHAR(300)  NOT NULL,   -- 'Download: 100 Mbps', 'Tặng Modem WiFi 6'...
    CoHo        BIT            NOT NULL DEFAULT 1,  -- 1: có (check), 0: không (x)
    ThuTu       INT            NOT NULL DEFAULT 0,
    CONSTRAINT FK_TinhNangGoi_GoiCuoc FOREIGN KEY (MaGoi) REFERENCES GoiCuoc(MaGoi)
);
GO

-- ============================================================
-- 7. BẢNG: DangKyDichVu (Đơn đăng ký dịch vụ từ form)
-- ============================================================
CREATE TABLE DangKyDichVu (
    MaDangKy        INT            PRIMARY KEY IDENTITY(1,1),
    MaNguoiDung     INT            NULL,               -- NULL nếu đăng ký khách
    MaGoi           INT            NULL,               -- Gói đã chọn (có thể null nếu chưa chọn)
    HoTen           NVARCHAR(100)  NOT NULL,
    SoDienThoai     VARCHAR(15)    NOT NULL,
    Email           VARCHAR(150)   NULL,
    DiaChiLapDat    NVARCHAR(300)  NOT NULL,
    TinhThanh       NVARCHAR(100)  NOT NULL,
    LoaiDichVu      NVARCHAR(150)  NULL,               -- Internet cáp quang, TV360, Camera, Combo...
    KhungGioHen     NVARCHAR(100)  NULL,               -- Buổi sáng, Buổi chiều, Buổi tối...
    GhiChu          NVARCHAR(500)  NULL,
    NgayDangKy      DATETIME       NOT NULL DEFAULT GETDATE(),
    NgayXuLy        DATETIME       NULL,               -- Ngày nhân viên xử lý
    NguoiXuLy       INT            NULL,               -- MaNguoiDung của nhân viên
    TrangThai       NVARCHAR(30)   NOT NULL DEFAULT N'ChoDuyet',
    -- 'ChoDuyet','DaXacNhan','DangLapDat','HoanThanh','DaHuy'
    CONSTRAINT FK_DangKy_NguoiDung FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung),
    CONSTRAINT FK_DangKy_GoiCuoc   FOREIGN KEY (MaGoi)       REFERENCES GoiCuoc(MaGoi),
    CONSTRAINT FK_DangKy_NhanVien  FOREIGN KEY (NguoiXuLy)   REFERENCES NguoiDung(MaNguoiDung)
);
GO

-- ============================================================
-- 8. BẢNG: HopDong (Hợp đồng dịch vụ đã ký)
-- ============================================================
CREATE TABLE HopDong (
    MaHopDong       INT            PRIMARY KEY IDENTITY(1,1),
    MaNguoiDung     INT            NOT NULL,
    MaGoi           INT            NOT NULL,
    MaDangKy        INT            NULL,               -- Liên kết đơn đăng ký gốc
    SoHopDong       VARCHAR(30)    NOT NULL UNIQUE,    -- VD: HD-2026-000001
    NgayKy          DATE           NOT NULL,
    NgayBatDau      DATE           NOT NULL,
    NgayKetThuc     DATE           NULL,
    GiaThucTe       DECIMAL(12,0)  NOT NULL,           -- Giá thực tế sau ưu đãi
    ThoiHanThang    INT            NOT NULL DEFAULT 12, -- Thời hạn hợp đồng (tháng)
    DiaChiLapDat    NVARCHAR(300)  NOT NULL,
    TinhThanh       NVARCHAR(100)  NOT NULL,
    GhiChu          NVARCHAR(500)  NULL,
    TrangThai       NVARCHAR(30)   NOT NULL DEFAULT N'DangHoatDong',
    -- 'DangHoatDong','HetHan','DaHuy','TamDung'
    CONSTRAINT FK_HopDong_NguoiDung FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung),
    CONSTRAINT FK_HopDong_GoiCuoc   FOREIGN KEY (MaGoi)       REFERENCES GoiCuoc(MaGoi),
    CONSTRAINT FK_HopDong_DangKy    FOREIGN KEY (MaDangKy)    REFERENCES DangKyDichVu(MaDangKy)
);
GO

-- ============================================================
-- 9. BẢNG: HoaDon (Hóa đơn hàng tháng)
-- ============================================================
CREATE TABLE HoaDon (
    MaHoaDon            INT            PRIMARY KEY IDENTITY(1,1),
    MaHopDong           INT            NOT NULL,
    MaNguoiDung         INT            NOT NULL,
    SoHoaDon            VARCHAR(30)    NOT NULL UNIQUE,    -- VD: HD2026030001
    ThangHoaDon         TINYINT        NOT NULL,           -- 1-12
    NamHoaDon           SMALLINT       NOT NULL,
    SoTienGoc           DECIMAL(12,0)  NOT NULL,
    SoTienGiam          DECIMAL(12,0)  NOT NULL DEFAULT 0,
    SoTienThanhToan     DECIMAL(12,0)  NOT NULL,
    NgayPhatHanh        DATE           NOT NULL DEFAULT GETDATE(),
    NgayHanThanhToan    DATE           NOT NULL,
    NgayThanhToan       DATETIME       NULL,
    TrangThai           NVARCHAR(20)   NOT NULL DEFAULT N'ChuaThanhToan',
    -- 'ChuaThanhToan','DaThanhToan','QuaHan','HuyBo'
    GhiChu              NVARCHAR(300)  NULL,
    CONSTRAINT FK_HoaDon_HopDong    FOREIGN KEY (MaHopDong)    REFERENCES HopDong(MaHopDong),
    CONSTRAINT FK_HoaDon_NguoiDung  FOREIGN KEY (MaNguoiDung)  REFERENCES NguoiDung(MaNguoiDung)
);
GO

-- ============================================================
-- 10. BẢNG: ThanhToan (Lịch sử giao dịch thanh toán)
-- ============================================================
CREATE TABLE ThanhToan (
    MaThanhToan         INT            PRIMARY KEY IDENTITY(1,1),
    MaHoaDon            INT            NOT NULL,
    MaNguoiDung         INT            NOT NULL,
    MaGiaoDich          VARCHAR(50)    NULL UNIQUE,    -- Mã từ cổng thanh toán
    HinhThucThanhToan   NVARCHAR(50)   NOT NULL,       -- 'TienMat','ChuyenKhoan','VNPAY','Momo','ZaloPay'
    SoTien              DECIMAL(12,0)  NOT NULL,
    NgayGiaoDich        DATETIME       NOT NULL DEFAULT GETDATE(),
    NganHang            NVARCHAR(100)  NULL,
    TrangThai           NVARCHAR(20)   NOT NULL DEFAULT N'ThanhCong',
    -- 'ThanhCong','ThatBai','DangXuLy','HoanTien'
    GhiChu              NVARCHAR(300)  NULL,
    CONSTRAINT FK_ThanhToan_HoaDon      FOREIGN KEY (MaHoaDon)    REFERENCES HoaDon(MaHoaDon),
    CONSTRAINT FK_ThanhToan_NguoiDung   FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung)
);
GO

-- ============================================================
-- 11. BẢNG: TichDiem (Viettel++ - Tích điểm thành viên)
-- ============================================================
CREATE TABLE TichDiem (
    MaTichDiem      INT            PRIMARY KEY IDENTITY(1,1),
    MaNguoiDung     INT            NOT NULL,
    SoDiem          INT            NOT NULL DEFAULT 0,   -- Dương: tích, Âm: tiêu
    LoaiDiem        NVARCHAR(30)   NOT NULL,             -- 'TichLuy','SuDung','HetHan'
    LyDo            NVARCHAR(300)  NULL,                 -- 'Thanh toán HD2026030001', 'Đổi ưu đãi'...
    NgayCapNhat     DATETIME       NOT NULL DEFAULT GETDATE(),
    HetHan          DATE           NULL,
    CONSTRAINT FK_TichDiem_NguoiDung FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung)
);
GO

-- ============================================================
-- 12. BẢNG: TinTuc (Tin tức, khuyến mãi, sự kiện)
-- ============================================================
CREATE TABLE TinTuc (
    MaTinTuc        INT            PRIMARY KEY IDENTITY(1,1),
    TieuDe          NVARCHAR(300)  NOT NULL,
    NoiDung         NVARCHAR(MAX)  NULL,
    TomTat          NVARCHAR(500)  NULL,
    AnhBia          VARCHAR(500)   NULL,
    LoaiTinTuc      NVARCHAR(30)   NOT NULL DEFAULT N'TinTuc',
    -- 'TinTuc','KhuyenMai','SuKien'
    NguoiDang       INT            NULL,
    NgayDang        DATETIME       NOT NULL DEFAULT GETDATE(),
    NgayCapNhat     DATETIME       NULL,
    LuotXem         INT            NOT NULL DEFAULT 0,
    TrangThai       TINYINT        NOT NULL DEFAULT 1,    -- 1: Hiện, 0: Ẩn
    CONSTRAINT FK_TinTuc_NguoiDung FOREIGN KEY (NguoiDang) REFERENCES NguoiDung(MaNguoiDung)
);
GO

-- ============================================================
-- 13. BẢNG: KhuyenMai (Mã giảm giá / chương trình ưu đãi)
-- ============================================================
CREATE TABLE KhuyenMai (
    MaKhuyenMai     INT            PRIMARY KEY IDENTITY(1,1),
    MaCode          VARCHAR(30)    NOT NULL UNIQUE,      -- VD: VIETTEL2026, SUMMER30
    TenKhuyenMai    NVARCHAR(200)  NOT NULL,
    MoTa            NVARCHAR(500)  NULL,
    LoaiGiam        NVARCHAR(20)   NOT NULL,             -- 'PhanTram','SoTien'
    GiaTriGiam      DECIMAL(10,2)  NOT NULL,             -- % hoặc VNĐ
    GiaTriGiamToiDa DECIMAL(12,0)  NULL,                 -- Tối đa giảm tối đa (VNĐ)
    SoLanSuDungToiDa INT           NULL,                 -- NULL = không giới hạn
    SoLanDaSuDung   INT            NOT NULL DEFAULT 0,
    NgayBatDau      DATETIME       NOT NULL,
    NgayKetThuc     DATETIME       NOT NULL,
    DieuKienToiThieu DECIMAL(12,0) NULL,                 -- Giá trị đơn tối thiểu
    ApDungChoGoi    VARCHAR(200)   NULL,                 -- NULL = tất cả gói
    TrangThai       TINYINT        NOT NULL DEFAULT 1
);
GO

-- ============================================================
-- 14. BẢNG: CuaHang (Cửa hàng Viettel gần khách hàng)
-- ============================================================
CREATE TABLE CuaHang (
    MaCuaHang   INT            PRIMARY KEY IDENTITY(1,1),
    TenCuaHang  NVARCHAR(200)  NOT NULL,
    DiaChi      NVARCHAR(300)  NOT NULL,
    TinhThanh   NVARCHAR(100)  NOT NULL,
    SoDienThoai VARCHAR(15)    NULL,
    Email       VARCHAR(150)   NULL,
    GioMoCua    VARCHAR(50)    NULL,    -- VD: '08:00 - 20:00'
    ViDoGPS     DECIMAL(10,7)  NULL,
    KinhDoGPS   DECIMAL(10,7)  NULL,
    TrangThai   TINYINT        NOT NULL DEFAULT 1
);
GO

-- ============================================================
-- 15. BẢNG: LichSuHoatDong (Audit log - theo dõi thao tác)
-- ============================================================
CREATE TABLE LichSuHoatDong (
    MaLog       INT            PRIMARY KEY IDENTITY(1,1),
    MaNguoiDung INT            NULL,
    HanhDong    NVARCHAR(100)  NOT NULL,   -- 'DangNhap','DangKy','ThanhToan',...
    LoaiDoiTuong NVARCHAR(50)  NULL,       -- 'HopDong','HoaDon','DangKy',...
    MaDoiTuong  INT            NULL,
    NoiDung     NVARCHAR(500)  NULL,
    DiaChi_IP   VARCHAR(50)    NULL,
    ThoiGian    DATETIME       NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_LichSu_NguoiDung FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung)
);
GO

-- ============================================================
-- INSERT DỮ LIỆU MẪU
-- ============================================================

-- Vai trò
INSERT INTO VaiTro (TenVaiTro, MoTa) VALUES
(N'Admin',      N'Quản trị viên hệ thống'),
(N'KhachHang',  N'Khách hàng sử dụng dịch vụ'),
(N'NhanVien',   N'Nhân viên Viettel');
GO

-- Loại dịch vụ
INSERT INTO LoaiDichVu (TenLoaiDichVu, MoTa, BieuTuong, ThuTuHienThi) VALUES
(N'Internet',   N'Internet cáp quang FTTH tốc độ cao', 'fas fa-wifi',      1),
(N'TV360',      N'Truyền hình số chất lượng cao',      'fas fa-tv',        2),
(N'Camera',     N'Camera giám sát thông minh AI',      'fas fa-camera',    3),
(N'Combo',      N'Gói combo kết hợp nhiều dịch vụ',    'fas fa-boxes',     4);
GO

-- Phân loại gói
INSERT INTO PhanLoaiGoi (TenPhanLoai, MoTa) VALUES
(N'Hộ gia đình',    N'Gói dành cho hộ gia đình, cá nhân'),
(N'Doanh nghiệp',   N'Gói dành cho doanh nghiệp, tổ chức'),
(N'Combo',          N'Gói combo kết hợp nhiều dịch vụ');
GO

-- Gói cước Internet - Hộ gia đình
INSERT INTO GoiCuoc (MaLoaiDichVu, MaPhanLoai, MaGoi_Code, TenGoi, LoaiGoi, GiaThang, TocDoTaiXuong, TocDoTaiLen, NoiBat, NhanHieu, ThuTuHienThi, MoTaNgan) VALUES
(1, 1, 'F30',   N'Gói F30',   N'Gói cơ bản',    170000,  30,   30,   0, NULL,           1, N'Gói Internet cơ bản 30 Mbps, phù hợp hộ ít thành viên'),
(1, 1, 'F100',  N'Gói F100',  N'Gói tiêu chuẩn',250000,  100,  100,  1, N'PHỔ BIẾN',    2, N'Gói Internet phổ biến 100 Mbps, tặng Modem WiFi 6'),
(1, 1, 'F200',  N'Gói F200',  N'Gói nâng cao',  350000,  200,  200,  0, NULL,           3, N'Gói Internet nâng cao 200 Mbps, tặng Modem WiFi 6 Pro'),
(1, 1, 'G1000', N'Gói G1000', N'Gói Gigabit',   500000,  1000, 1000, 0, NULL,           4, N'Gói Internet tốc độ Gigabit 1000 Mbps, modem WiFi 6E');

-- Gói cước Internet - Doanh nghiệp
INSERT INTO GoiCuoc (MaLoaiDichVu, MaPhanLoai, MaGoi_Code, TenGoi, LoaiGoi, GiaThang, TocDoTaiXuong, TocDoTaiLen, SoIPTinh, SLAPercent, NoiBat, NhanHieu, ThuTuHienThi, MoTaNgan) VALUES
(1, 2, 'BIZ100',  N'BIZ 100',  N'Doanh nghiệp nhỏ',   450000,  100,  100,  1,  99.50,  0, NULL,          1, N'Internet doanh nghiệp 100 Mbps, 1 IP tĩnh, SLA 99.5%'),
(1, 2, 'BIZ500',  N'BIZ 500',  N'Doanh nghiệp vừa',   900000,  500,  500,  5,  99.90,  1, N'BEST SELLER', 2, N'Internet doanh nghiệp 500 Mbps, 5 IP tĩnh, SLA 99.9%'),
(1, 2, 'BIZ1000', N'BIZ 1000', N'Doanh nghiệp lớn',   1500000, 1000, 1000, 16, 99.99,  0, NULL,          3, N'Internet doanh nghiệp 1Gbps, 16 IP tĩnh, SLA 99.99%');

-- Gói Combo
INSERT INTO GoiCuoc (MaLoaiDichVu, MaPhanLoai, MaGoi_Code, TenGoi, LoaiGoi, GiaThang, TocDoTaiXuong, TocDoTaiLen, NoiBat, NhanHieu, ThuTuHienThi, MoTaNgan) VALUES
(4, 3, 'COMBO1', N'Internet + TV360',       N'Combo cơ bản',   320000, 100, 100, 0, NULL,              1, N'Internet 100Mbps + TV360 cơ bản 150+ kênh'),
(4, 3, 'COMBO2', N'Internet + TV + Camera', N'Combo cao cấp',  480000, 200, 200, 1, N'GIÁ TRỊ NHẤT',   2, N'Internet 200Mbps + TV360 Premium + 2 Camera AI'),
(4, 3, 'COMBO3', N'Smart Home',             N'Combo gia đình', 690000, 500, 500, 0, NULL,              3, N'Internet 500Mbps + TV360 VIP + 4 Camera AI toàn nhà');
GO

-- Tính năng gói F30
INSERT INTO TinhNangGoi (MaGoi, NoiDung, CoHo, ThuTu) VALUES
(1, N'Download: 30 Mbps', 1, 1),
(1, N'Upload: 30 Mbps', 1, 2),
(1, N'Không giới hạn dung lượng', 1, 3),
(1, N'Hỗ trợ 24/7', 1, 4),
(1, N'Modem WiFi basic', 1, 5),
(1, N'WiFi 6 Mesh', 0, 6);

-- Tính năng gói F100
INSERT INTO TinhNangGoi (MaGoi, NoiDung, CoHo, ThuTu) VALUES
(2, N'Download: 100 Mbps', 1, 1),
(2, N'Upload: 100 Mbps', 1, 2),
(2, N'Không giới hạn dung lượng', 1, 3),
(2, N'Tặng Modem WiFi 6', 1, 4),
(2, N'Hỗ trợ 24/7', 1, 5),
(2, N'3 tháng TV360 miễn phí', 1, 6);

-- Tính năng gói F200
INSERT INTO TinhNangGoi (MaGoi, NoiDung, CoHo, ThuTu) VALUES
(3, N'Download: 200 Mbps', 1, 1),
(3, N'Upload: 200 Mbps', 1, 2),
(3, N'Không giới hạn dung lượng', 1, 3),
(3, N'Tặng Modem WiFi 6 Pro', 1, 4),
(3, N'Hỗ trợ 24/7', 1, 5),
(3, N'6 tháng TV360 miễn phí', 1, 6);

-- Tính năng gói G1000
INSERT INTO TinhNangGoi (MaGoi, NoiDung, CoHo, ThuTu) VALUES
(4, N'Download: 1000 Mbps', 1, 1),
(4, N'Upload: 1000 Mbps', 1, 2),
(4, N'Không giới hạn dung lượng', 1, 3),
(4, N'Tặng Modem WiFi 6E Mesh', 1, 4),
(4, N'Hỗ trợ ưu tiên VIP 24/7', 1, 5),
(4, N'12 tháng TV360 miễn phí', 1, 6);

-- Tính năng gói BIZ100
INSERT INTO TinhNangGoi (MaGoi, NoiDung, CoHo, ThuTu) VALUES
(5, N'100 Mbps đối xứng', 1, 1),
(5, N'1 IP tĩnh', 1, 2),
(5, N'SLA 99.5%', 1, 3),
(5, N'Hỗ trợ kỹ thuật 24/7', 1, 4);

-- Tính năng gói BIZ500
INSERT INTO TinhNangGoi (MaGoi, NoiDung, CoHo, ThuTu) VALUES
(6, N'500 Mbps đối xứng', 1, 1),
(6, N'5 IP tĩnh', 1, 2),
(6, N'SLA 99.9%', 1, 3),
(6, N'Quản lý tài khoản riêng', 1, 4),
(6, N'Báo cáo lưu lượng', 1, 5);

-- Tính năng gói BIZ1000
INSERT INTO TinhNangGoi (MaGoi, NoiDung, CoHo, ThuTu) VALUES
(7, N'1000 Mbps đối xứng', 1, 1),
(7, N'16 IP tĩnh', 1, 2),
(7, N'SLA 99.99%', 1, 3),
(7, N'Kênh nội dung ưu tiên', 1, 4),
(7, N'Backup link', 1, 5);

-- Tính năng gói COMBO1
INSERT INTO TinhNangGoi (MaGoi, NoiDung, CoHo, ThuTu) VALUES
(8, N'Internet 100 Mbps', 1, 1),
(8, N'TV360 cơ bản 150+ kênh', 1, 2),
(8, N'Modem WiFi + Đầu thu TV', 1, 3),
(8, N'Miễn phí lắp đặt', 1, 4);

-- Tính năng gói COMBO2
INSERT INTO TinhNangGoi (MaGoi, NoiDung, CoHo, ThuTu) VALUES
(9, N'Internet 200 Mbps', 1, 1),
(9, N'TV360 Premium 300+ kênh', 1, 2),
(9, N'2 Camera AI ngoài trời', 1, 3),
(9, N'Lưu trữ cloud 30 ngày', 1, 4),
(9, N'App quản lý Viettel Home', 1, 5);

-- Tính năng gói COMBO3
INSERT INTO TinhNangGoi (MaGoi, NoiDung, CoHo, ThuTu) VALUES
(10, N'Internet 500 Mbps', 1, 1),
(10, N'TV360 VIP 500+ kênh + VOD', 1, 2),
(10, N'4 Camera AI toàn nhà', 1, 3),
(10, N'Lưu trữ cloud 90 ngày', 1, 4),
(10, N'Smarthome Viettel', 1, 5);
GO

-- Tài khoản quản trị (mật khẩu: Admin@2026 - lưu hash thực tế)
INSERT INTO NguoiDung (MaVaiTro, HoTen, SoDienThoai, Email, MatKhau, TrangThai) VALUES
(1, N'Quản trị hệ thống',   '18008098',   'admin@viettel.vn',       'HASH_ADMIN_PASSWORD',  1),
(3, N'Nguyễn Văn Nhân Viên','0901000001', 'nhanvien01@viettel.vn',  'HASH_NV_PASSWORD',     1);

-- Tài khoản khách hàng mẫu
INSERT INTO NguoiDung (MaVaiTro, HoTen, SoDienThoai, Email, MatKhau, DiaChi, TinhThanh, TrangThai) VALUES
(2, N'Nguyễn Văn An',       '0912345678', 'nguyenvanan@gmail.com',  'HASH_KH_PASSWORD', N'123 Lê Lợi, Phường 1', N'Hồ Chí Minh', 1),
(2, N'Trần Thị Bình',       '0987654321', 'tranthib@gmail.com',     'HASH_KH_PASSWORD', N'45 Nguyễn Huệ, Quận 1', N'Hồ Chí Minh', 1),
(2, N'Lê Văn Cường',        '0971234567', 'levancuong@gmail.com',   'HASH_KH_PASSWORD', N'78 Hoàng Diệu, Quận Hai Bà Trưng', N'Hà Nội', 1);
GO

-- Khuyến mãi mẫu
INSERT INTO KhuyenMai (MaCode, TenKhuyenMai, MoTa, LoaiGiam, GiaTriGiam, SoLanSuDungToiDa, NgayBatDau, NgayKetThuc, DieuKienToiThieu) VALUES
('VIETTEL2026',  N'Mừng năm mới 2026 - Giảm 20%',         N'Áp dụng cho đăng ký mới trong tháng 1/2026', 'PhanTram', 20.00, 500, '2026-01-01', '2026-03-31', 200000),
('SUMMER30',     N'Ưu đãi hè - Giảm 30K',                 N'Giảm 30.000đ cho tháng đầu tiên',           'SoTien',   30000, NULL, '2026-03-01', '2026-08-31', 170000),
('NEWCUSTOMER',  N'Khách hàng mới - 1 tháng miễn phí',    N'Tặng 1 tháng cước cho khách đăng ký lần đầu','PhanTram', 100.00, 1000, '2026-01-01', '2026-12-31', 170000);
GO

-- Cửa hàng mẫu
INSERT INTO CuaHang (TenCuaHang, DiaChi, TinhThanh, SoDienThoai, GioMoCua) VALUES
(N'Viettel Store Hồ Chí Minh - Quận 1',          N'1 Phạm Ngọc Thạch, P.Bến Nghé, Q.1',          N'Hồ Chí Minh', '02838222888', N'08:00 - 20:00'),
(N'Viettel Store Hồ Chí Minh - Bình Thạnh',      N'255 Xô Viết Nghệ Tĩnh, P.24, Q.Bình Thạnh',  N'Hồ Chí Minh', '02835118888', N'08:00 - 20:00'),
(N'Viettel Store Hà Nội - Hoàn Kiếm',            N'1 Tràng Tiền, P.Tràng Tiền, Q.Hoàn Kiếm',    N'Hà Nội',       '02439439999', N'08:00 - 20:00'),
(N'Viettel Store Đà Nẵng',                        N'255 Hùng Vương, Q.Thanh Khê',                  N'Đà Nẵng',      '02363559999', N'08:00 - 20:00');
GO

-- Tin tức mẫu
INSERT INTO TinTuc (TieuDe, TomTat, LoaiTinTuc, NguoiDang, TrangThai) VALUES
(N'Viettel ra mắt gói Internet G1000 - Tốc độ Gigabit giá tốt nhất',
 N'Viettel Telecom chính thức triển khai gói cước Internet G1000 với tốc độ lên tới 1000 Mbps, giá chỉ 500.000đ/tháng.',
 N'TinTuc', 1, 1),
(N'Chương trình khuyến mãi đặc biệt tháng 3/2026',
 N'Đăng ký Internet mới trong tháng 3 được giảm ngay 30.000đ tháng đầu tiên, áp dụng tất cả gói cước.',
 N'KhuyenMai', 1, 1),
(N'Viettel mở rộng phủ sóng cáp quang FTTH toàn quốc',
 N'Viettel tiếp tục đầu tư mở rộng hạ tầng cáp quang FTTH đến tất cả các tỉnh thành trên cả nước.',
 N'SuKien', 1, 1);
GO

-- ============================================================
-- 16. BẢNG: DanhMucSanPham (Danh mục sản phẩm - Viettel Shop)
-- ============================================================
CREATE TABLE DanhMucSanPham (
    MaDanhMuc       INT            PRIMARY KEY IDENTITY(1,1),
    TenDanhMuc      NVARCHAR(150)  NOT NULL,   -- Modem/Router, Đầu thu TV, Camera, Phụ kiện...
    MoTa            NVARCHAR(500)  NULL,
    BieuTuong       VARCHAR(100)   NULL,        -- icon class Font Awesome
    MaDanhMucCha    INT            NULL,        -- Danh mục cha (hỗ trợ đệ quy)
    ThuTuHienThi    INT            NOT NULL DEFAULT 0,
    TrangThai       TINYINT        NOT NULL DEFAULT 1,
    CONSTRAINT FK_DanhMucSanPham_Cha FOREIGN KEY (MaDanhMucCha) REFERENCES DanhMucSanPham(MaDanhMuc)
);
GO

-- ============================================================
-- 17. BẢNG: SanPham (Sản phẩm bán tại Viettel Shop)
-- Ảnh lưu trực tiếp trong bảng (HinhAnhData): tương tự QLCuaHangBia
-- Không cần bảng HinhAnhSanPham rời
-- ============================================================
CREATE TABLE SanPham (
    MaSanPham       INT            PRIMARY KEY IDENTITY(1,1),
    MaDanhMuc       INT            NOT NULL,
    MaSanPham_SKU   VARCHAR(50)    NOT NULL UNIQUE,  -- Mã SKU: VIETTEL-WIFI6, VT-CAM-AI-01...
    TenSanPham      NVARCHAR(200)  NOT NULL,
    MoTaNgan        NVARCHAR(500)  NULL,
    MoTaDayDu       NVARCHAR(MAX)  NULL,
    ThongSoKyThuat  NVARCHAR(MAX)  NULL,             -- JSON hoặc text mô tả thông số
    GiaBan          DECIMAL(12,0)  NOT NULL,          -- Giá niêm yết
    GiaKhuyenMai    DECIMAL(12,0)  NULL,              -- Giá ưu đãi (nếu có)
    AnhDaiDien      VARCHAR(500)   NULL,              -- Tên / đường dẫn file ảnh (phục vụ fallback)
    HinhAnhData     VARBINARY(MAX) NULL,              -- Ảnh nhị phân lưu trực tiếp trong DB
    ThuongHieu      NVARCHAR(100)  NULL,              -- Viettel, Huawei, ZTE, Dahua...
    XuatXu          NVARCHAR(100)  NULL,
    BaoHanhThang    INT            NOT NULL DEFAULT 12,
    SoLuongTon      INT            NOT NULL DEFAULT 0,
    SoLuongDaBan    INT            NOT NULL DEFAULT 0,
    DiemDanhGia     DECIMAL(3,2)   NOT NULL DEFAULT 0.00,  -- 0.00 - 5.00
    SoLuotDanhGia   INT            NOT NULL DEFAULT 0,
    LuotXem         INT            NOT NULL DEFAULT 0,     -- Số lượt xem (tương tự QLCuaHangBia)
    NoiBat          BIT            NOT NULL DEFAULT 0,      -- Sản phẩm nổi bật hiển thị trang chủ
    ThuTuHienThi    INT            NOT NULL DEFAULT 0,
    NgayTao         DATETIME       NOT NULL DEFAULT GETDATE(),
    NgayCapNhat     DATETIME       NULL,
    TrangThai       TINYINT        NOT NULL DEFAULT 1,  -- 1:Bán, 0:Ngừng bán
    CONSTRAINT FK_SanPham_DanhMuc FOREIGN KEY (MaDanhMuc) REFERENCES DanhMucSanPham(MaDanhMuc)
);
GO

-- ============================================================
-- 19. BẢNG: GoiCuoc_SanPham (Thiết bị đi kèm theo gói cước)
-- ============================================================
CREATE TABLE GoiCuoc_SanPham (
    MaGoiSanPham    INT            PRIMARY KEY IDENTITY(1,1),
    MaGoi           INT            NOT NULL,
    MaSanPham       INT            NOT NULL,
    SoLuong         INT            NOT NULL DEFAULT 1,   -- Số lượng thiết bị tặng kèm
    LaTang          BIT            NOT NULL DEFAULT 1,   -- 1: Tặng, 0: Bán kèm (giảm giá)
    GiaBanKem       DECIMAL(12,0)  NULL,                 -- Giá nếu bán kèm (không tặng)
    GhiChu          NVARCHAR(300)  NULL,                 -- 'Tặng kèm khi đăng ký 12 tháng'
    CONSTRAINT FK_GoiSanPham_GoiCuoc  FOREIGN KEY (MaGoi)       REFERENCES GoiCuoc(MaGoi),
    CONSTRAINT FK_GoiSanPham_SanPham  FOREIGN KEY (MaSanPham)   REFERENCES SanPham(MaSanPham),
    CONSTRAINT UQ_GoiCuoc_SanPham     UNIQUE (MaGoi, MaSanPham)
);
GO

-- ============================================================
-- 20. BẢNG: DonHang (Đơn hàng mua sản phẩm tại Viettel Shop)
-- ============================================================
CREATE TABLE DonHang (
    MaDonHang           INT            PRIMARY KEY IDENTITY(1,1),
    MaNguoiDung         INT            NULL,               -- NULL nếu mua không cần tài khoản
    SoDonHang           VARCHAR(30)    NOT NULL UNIQUE,    -- VD: DH-2026-000001
    HoTenNguoiNhan      NVARCHAR(100)  NOT NULL,
    SoDienThoaiNhan     VARCHAR(15)    NOT NULL,
    EmailNhan           VARCHAR(150)   NULL,
    DiaChiNhan          NVARCHAR(300)  NOT NULL,
    TinhThanhNhan       NVARCHAR(100)  NOT NULL,
    TongTienHang        DECIMAL(12,0)  NOT NULL,           -- Tổng tiền sản phẩm
    PhiVanChuyen        DECIMAL(12,0)  NOT NULL DEFAULT 0,
    TienGiam            DECIMAL(12,0)  NOT NULL DEFAULT 0, -- Giảm giá từ mã KM
    TongThanhToan       DECIMAL(12,0)  NOT NULL,           -- Tổng cuối cùng
    MaKhuyenMai         INT            NULL,
    HinhThucThanhToan   NVARCHAR(50)   NOT NULL DEFAULT N'COD',
    -- 'COD','ChuyenKhoan','VNPAY','Momo','ZaloPay'
    GhiChuDonHang       NVARCHAR(500)  NULL,
    NgayDatHang         DATETIME       NOT NULL DEFAULT GETDATE(),
    NgayXacNhan         DATETIME       NULL,
    NgayGiaoHang        DATETIME       NULL,
    NgayHoanThanh       DATETIME       NULL,
    TrangThai           NVARCHAR(30)   NOT NULL DEFAULT N'ChoDuyet',
    -- 'ChoDuyet','DaXacNhan','DangGiao','DaGiao','HoanThanh','DaHuy','HoanHang'
    CONSTRAINT FK_DonHang_NguoiDung  FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung),
    CONSTRAINT FK_DonHang_KhuyenMai  FOREIGN KEY (MaKhuyenMai) REFERENCES KhuyenMai(MaKhuyenMai)
);
GO

-- ============================================================
-- 21. BẢNG: ChiTietDonHang (Chi tiết từng sản phẩm trong đơn hàng)
-- ============================================================
CREATE TABLE ChiTietDonHang (
    MaChiTiet   INT            PRIMARY KEY IDENTITY(1,1),
    MaDonHang   INT            NOT NULL,
    MaSanPham   INT            NOT NULL,
    TenSanPham  NVARCHAR(200)  NOT NULL,   -- Lưu tên tại thời điểm mua (tránh mất dữ liệu khi đổi tên)
    DonGia      DECIMAL(12,0)  NOT NULL,   -- Giá tại thời điểm mua
    SoLuong     INT            NOT NULL DEFAULT 1,
    ThanhTien   DECIMAL(12,0)  NOT NULL,   -- DonGia * SoLuong
    GhiChu      NVARCHAR(300)  NULL,
    CONSTRAINT FK_ChiTiet_DonHang  FOREIGN KEY (MaDonHang) REFERENCES DonHang(MaDonHang),
    CONSTRAINT FK_ChiTiet_SanPham  FOREIGN KEY (MaSanPham) REFERENCES SanPham(MaSanPham)
);
GO

-- ============================================================
-- 22. BẢNG: DanhGiaSanPham (Đánh giá, nhận xét sản phẩm)
-- ============================================================
CREATE TABLE DanhGiaSanPham (
    MaDanhGia       INT            PRIMARY KEY IDENTITY(1,1),
    MaSanPham       INT            NOT NULL,
    MaNguoiDung     INT            NOT NULL,
    MaDonHang       INT            NULL,                  -- Kiểm tra đã mua chưa
    DiemDanhGia     TINYINT        NOT NULL,              -- 1-5 sao
    TieuDe          NVARCHAR(200)  NULL,
    NoiDung         NVARCHAR(1000) NULL,
    NgayDanhGia     DATETIME       NOT NULL DEFAULT GETDATE(),
    DuocDuyet       BIT            NOT NULL DEFAULT 0,    -- Admin duyệt mới hiển thị
    CONSTRAINT FK_DanhGia_SanPham   FOREIGN KEY (MaSanPham)   REFERENCES SanPham(MaSanPham),
    CONSTRAINT FK_DanhGia_NguoiDung FOREIGN KEY (MaNguoiDung) REFERENCES NguoiDung(MaNguoiDung),
    CONSTRAINT FK_DanhGia_DonHang   FOREIGN KEY (MaDonHang)   REFERENCES DonHang(MaDonHang),
    CONSTRAINT UQ_DanhGia_NguoiDung_SanPham UNIQUE (MaNguoiDung, MaSanPham)  -- Mỗi người đánh giá 1 lần/sản phẩm
);
GO

-- ============================================================
-- INSERT DỮ LIỆU MẪU - DANH MỤC SẢN PHẨM
-- ============================================================
INSERT INTO DanhMucSanPham (TenDanhMuc, MoTa, BieuTuong, ThuTuHienThi) VALUES
(N'Modem / Router WiFi',    N'Thiết bị phát sóng WiFi, modem cáp quang FTTH',    'fas fa-wifi',          1),
(N'Đầu thu TV360',          N'Đầu thu truyền hình số TV360, Android TV box',      'fas fa-tv',            2),
(N'Camera giám sát',        N'Camera IP WiFi, camera AI nhận diện thông minh',    'fas fa-camera',        3),
(N'Phụ kiện mạng',          N'Dây cáp mạng, switch, hub, patch panel...',         'fas fa-network-wired', 4),
(N'Thiết bị Smarthome',     N'Ổ cắm thông minh, cảm biến, điều khiển nhà thông minh', 'fas fa-home',     5);
GO

-- INSERT DỮ LIỆU MẪU - SẢN PHẨM
INSERT INTO SanPham (MaDanhMuc, MaSanPham_SKU, TenSanPham, MoTaNgan, GiaBan, GiaKhuyenMai, ThuongHieu, XuatXu, BaoHanhThang, SoLuongTon, NoiBat, ThuTuHienThi, ThongSoKyThuat) VALUES
-- Modem / Router WiFi
(1, 'VT-WIFI-BASIC',    N'Modem WiFi Viettel Basic',
 N'Modem cáp quang FTTH tích hợp WiFi 2.4GHz, 4 cổng LAN, phù hợp gói F30',
 450000, NULL, N'Viettel', N'Việt Nam', 12, 200, 0, 1,
 N'Chuẩn WiFi: 802.11n; Băng tần: 2.4GHz; Tốc độ WiFi: 300 Mbps; Cổng LAN: 4x100Mbps; Cổng WAN: 1xGigabit'),

(1, 'VT-WIFI6-AX1800',  N'Modem WiFi 6 AX1800 Viettel',
 N'Modem cáp quang FTTH WiFi 6 băng tần kép, chuẩn AX1800, tặng kèm gói F100',
 990000, 850000, N'Viettel', N'Việt Nam', 24, 150, 1, 2,
 N'Chuẩn WiFi: 802.11ax (WiFi 6); Băng tần kép: 2.4GHz+5GHz; Tốc độ: 1800 Mbps; Cổng LAN: 4xGigabit; Cổng WAN: 1xGigabit; MU-MIMO: 2x2'),

(1, 'VT-WIFI6-PRO',     N'Modem WiFi 6 Pro AX3000 Viettel',
 N'Modem WiFi 6 Pro băng tần kép AX3000, hiệu năng cao, tặng kèm gói F200',
 1490000, 1290000, N'Viettel', N'Việt Nam', 24, 100, 1, 3,
 N'Chuẩn WiFi: 802.11ax (WiFi 6); Băng tần kép: 2.4GHz+5GHz; Tốc độ: 3000 Mbps; Cổng LAN: 4xGigabit; Cổng WAN: 2.5G; MU-MIMO: 4x4; OFDMA: Có'),

(1, 'VT-WIFI6E-MESH',   N'Bộ Mesh WiFi 6E Viettel (2 node)',
 N'Hệ thống Mesh WiFi 6E băng ba, phủ sóng toàn nhà, tặng kèm gói G1000',
 2990000, 2690000, N'Viettel', N'Việt Nam', 24, 50, 1, 4,
 N'Chuẩn WiFi: 802.11axe (WiFi 6E); Băng tần ba: 2.4GHz+5GHz+6GHz; Tốc độ: 7200 Mbps; Phủ sóng: ~300m²; MU-MIMO: 4x4; Số node: 2'),

(1, 'VT-MESH-NODE',     N'Node mở rộng Mesh WiFi Viettel',
 N'Node mở rộng thêm vùng phủ sóng cho hệ thống Mesh WiFi Viettel',
 990000, NULL, N'Viettel', N'Việt Nam', 12, 80, 0, 5,
 N'Chuẩn WiFi: 802.11ax (WiFi 6); Băng tần kép; Tốc độ: 1800 Mbps; Tương thích: Hệ thống Mesh Viettel'),

-- Đầu thu TV360
(2, 'TV360-BOX-BASIC',  N'Đầu thu TV360 Basic Android TV',
 N'Đầu thu truyền hình số TV360 Basic, Android TV 9.0, 150+ kênh HD',
 590000, 490000, N'Viettel', N'Việt Nam', 12, 120, 0, 1,
 N'Hệ điều hành: Android TV 9.0; RAM: 1GB; ROM: 8GB; Kết nối: WiFi 2.4GHz, HDMI, USB 2.0; Độ phân giải: Full HD 1080p'),

(2, 'TV360-BOX-PREMIUM',N'Đầu thu TV360 Premium 4K',
 N'Đầu thu TV360 Premium hỗ trợ 4K HDR, Android TV 11, 300+ kênh, VOD phim HD',
 990000, 790000, N'Viettel', N'Việt Nam', 24, 100, 1, 2,
 N'Hệ điều hành: Android TV 11; RAM: 2GB; ROM: 16GB; Kết nối: WiFi 6, Bluetooth 5.0, HDMI 2.1, USB 3.0; Độ phân giải: 4K UHD HDR10'),

(2, 'TV360-BOX-VIP',    N'Đầu thu TV360 VIP 4K Dolby',
 N'Đầu thu TV360 VIP cao cấp 4K Dolby Vision, Android TV 12, 500+ kênh + VOD không giới hạn',
 1490000, 1190000, N'Viettel', N'Việt Nam', 24, 60, 1, 3,
 N'Hệ điều hành: Android TV 12; RAM: 4GB; ROM: 32GB; Kết nối: WiFi 6E, Bluetooth 5.1, HDMI 2.1, USB 3.0x2; Dolby Vision & Atmos; Độ phân giải: 4K UHD'),

-- Camera giám sát
(3, 'VT-CAM-INDOOR-1080',N'Camera WiFi Trong nhà Viettel 1080P',
 N'Camera IP WiFi trong nhà Full HD 1080P, xoay 360°, đàm thoại 2 chiều, lưu cloud',
 590000, 490000, N'Viettel', N'Việt Nam', 12, 200, 0, 1,
 N'Độ phân giải: Full HD 1080P; Góc nhìn: 360° xoay ngang, 90° xoay dọc; Đêm: Night Vision 10m; Kết nối: WiFi 2.4GHz; Lưu trữ: Thẻ nhớ microSD + Cloud; Tính năng: AI phát hiện chuyển động, đàm thoại 2 chiều'),

(3, 'VT-CAM-OUTDOOR-AI',N'Camera AI Ngoài trời Viettel 2MP',
 N'Camera IP WiFi ngoài trời, chống nước IP67, AI nhận diện người/xe, cảnh báo thông minh',
 890000, 790000, N'Viettel', N'Việt Nam', 24, 180, 1, 2,
 N'Độ phân giải: 2MP (1920x1080); Chống nước: IP67; Night Vision: 30m; Kết nối: WiFi 2.4GHz/5GHz; AI: Nhận diện người, xe cộ; Cảnh báo: Push notification; Lưu trữ: Cloud 30 ngày + thẻ nhớ'),

(3, 'VT-CAM-4K-AI',     N'Camera AI 4K Ngoài trời Viettel Pro',
 N'Camera IP WiFi 4K ngoài trời cao cấp, AI nhận diện khuôn mặt, màu sắc ban đêm',
 1490000, 1290000, N'Viettel', N'Việt Nam', 24, 80, 1, 3,
 N'Độ phân giải: 4K (3840x2160); Chống nước: IP67; Night Vision màu: 30m; Kết nối: WiFi 6 2.4GHz/5GHz; AI: Nhận diện khuôn mặt, biển số xe; Lưu trữ: Cloud 90 ngày + NAS'),

-- Phụ kiện mạng
(4, 'VT-CABLE-CAT6-5M', N'Dây cáp mạng Cat6 5m Viettel',
 N'Cáp mạng Cat6 UTP 5 mét, đầu bấm sẵn RJ45, tốc độ Gigabit',
 45000, NULL, N'Viettel', N'Việt Nam', 6, 500, 0, 1,
 N'Chuẩn: Cat6 UTP; Chiều dài: 5m; Tốc độ: Gigabit 1000Mbps; Đầu kết nối: RJ45 đúc sẵn'),

(4, 'VT-SWITCH-5P',     N'Switch mạng 5 cổng Gigabit Viettel',
 N'Switch mạng 5 cổng Gigabit không quản lý, tự động nhận diện tốc độ',
 290000, 250000, N'Viettel', N'Việt Nam', 12, 100, 0, 2,
 N'Số cổng: 5x Gigabit RJ45; Tốc độ chuyển mạch: 10Gbps; Tiêu chuẩn: IEEE 802.3ab; Nguồn: Adapter 5V'),

-- Thiết bị Smarthome
(5, 'VT-SMART-PLUG',    N'Ổ cắm thông minh WiFi Viettel',
 N'Ổ cắm WiFi điều khiển từ xa qua app, hẹn giờ, đo tiêu thụ điện năng',
 145000, 125000, N'Viettel', N'Việt Nam', 12, 300, 0, 1,
 N'Kết nối: WiFi 2.4GHz; Điều khiển: App Viettel Home / Google Home / Alexa; Tải tối đa: 2200W/10A; Tính năng: Hẹn giờ, đo điện năng, bật/tắt từ xa'),

(5, 'VT-DOORBELL-AI',   N'Chuông cửa thông minh AI Viettel',
 N'Chuông cửa video WiFi AI nhận diện khuôn mặt, đàm thoại 2 chiều, ghi hình tự động',
 890000, 790000, N'Viettel', N'Việt Nam', 12, 60, 1, 2,
 N'Camera: 2MP Full HD; Góc nhìn: 180°; Kết nối: WiFi 2.4GHz; AI: Nhận diện khuôn mặt; Âm thanh: Loa + mic 2 chiều; Lưu trữ: Cloud + thẻ nhớ; Chống nước: IP65');
GO

-- INSERT DỮ LIỆU MẪU - THIẾT BỊ ĐI KÈM GÓI CƯỚC
-- MaGoi: 1=F30, 2=F100, 3=F200, 4=G1000, 5=BIZ100, 6=BIZ500, 7=BIZ1000, 8=COMBO1, 9=COMBO2, 10=COMBO3
-- MaSanPham: 1=WIFI-BASIC, 2=WIFI6, 3=WIFI6-PRO, 4=WIFI6E-MESH, 5=MESH-NODE, 6=TV360-BASIC, 7=TV360-PREMIUM, 8=TV360-VIP, 9=CAM-INDOOR, 10=CAM-OUTDOOR-AI, 11=CAM-4K, 12=CABLE-5M, 13=SWITCH-5P, 14=SMART-PLUG, 15=DOORBELL-AI
INSERT INTO GoiCuoc_SanPham (MaGoi, MaSanPham, SoLuong, LaTang, GhiChu) VALUES
(1,  1,  1, 1, N'Tặng kèm Modem WiFi Basic khi đăng ký gói F30'),
(2,  2,  1, 1, N'Tặng kèm Modem WiFi 6 AX1800 khi đăng ký gói F100'),
(3,  3,  1, 1, N'Tặng kèm Modem WiFi 6 Pro AX3000 khi đăng ký gói F200'),
(4,  4,  1, 1, N'Tặng kèm Bộ Mesh WiFi 6E (2 node) khi đăng ký gói G1000'),
(5,  2,  1, 1, N'Tặng kèm Modem WiFi 6 khi đăng ký gói BIZ100'),
(6,  3,  1, 1, N'Tặng kèm Modem WiFi 6 Pro khi đăng ký gói BIZ500'),
(7,  4,  1, 1, N'Tặng kèm Mesh WiFi 6E khi đăng ký gói BIZ1000'),
(8,  2,  1, 1, N'Tặng kèm Modem WiFi 6 khi đăng ký Combo 1'),
(8,  6,  1, 1, N'Tặng kèm Đầu thu TV360 Basic khi đăng ký Combo 1'),
(9,  3,  1, 1, N'Tặng kèm Modem WiFi 6 Pro khi đăng ký Combo 2'),
(9,  7,  1, 1, N'Tặng kèm Đầu thu TV360 Premium 4K khi đăng ký Combo 2'),
(9,  10, 2, 1, N'Tặng kèm 2 Camera AI ngoài trời khi đăng ký Combo 2'),
(10, 4,  1, 1, N'Tặng kèm Mesh WiFi 6E khi đăng ký Smart Home'),
(10, 8,  1, 1, N'Tặng kèm Đầu thu TV360 VIP 4K Dolby khi đăng ký Smart Home'),
(10, 10, 4, 1, N'Tặng kèm 4 Camera AI ngoài trời khi đăng ký Smart Home');
GO

-- INSERT DỮ LIỆU MẪU - ĐƠN HÀNG MẪU
INSERT INTO DonHang (MaNguoiDung, SoDonHang, HoTenNguoiNhan, SoDienThoaiNhan, EmailNhan, DiaChiNhan, TinhThanhNhan, TongTienHang, PhiVanChuyen, TienGiam, TongThanhToan, HinhThucThanhToan, TrangThai, NgayDatHang, NgayXacNhan) VALUES
(3, 'DH-2026-000001', N'Nguyễn Văn An', '0912345678', 'nguyenvanan@gmail.com',
 N'123 Lê Lợi, Phường 1', N'Hồ Chí Minh',
 990000, 0, 0, 990000, N'VNPAY', N'DaGiao', '2026-03-01 10:30:00', '2026-03-01 11:00:00'),

(4, 'DH-2026-000002', N'Trần Thị Bình', '0987654321', 'tranthib@gmail.com',
 N'45 Nguyễn Huệ, Quận 1', N'Hồ Chí Minh',
 1480000, 30000, 0, 1510000, N'COD', N'DangGiao', '2026-03-08 14:15:00', '2026-03-08 15:00:00'),

(5, 'DH-2026-000003', N'Lê Văn Cường', '0971234567', 'levancuong@gmail.com',
 N'78 Hoàng Diệu, Quận Hai Bà Trưng', N'Hà Nội',
 590000, 30000, 59000, 561000, N'Momo', N'ChoDuyet', '2026-03-10 09:00:00', NULL);
GO

-- Chi tiết đơn hàng 1
INSERT INTO ChiTietDonHang (MaDonHang, MaSanPham, TenSanPham, DonGia, SoLuong, ThanhTien) VALUES
(1, 2, N'Modem WiFi 6 AX1800 Viettel', 850000, 1, 850000),
(1, 12, N'Dây cáp mạng Cat6 5m Viettel', 45000, 3, 135000);     -- Lưu ý: 850000+135000=985000 (demo)

-- Chi tiết đơn hàng 2
INSERT INTO ChiTietDonHang (MaDonHang, MaSanPham, TenSanPham, DonGia, SoLuong, ThanhTien) VALUES
(2, 7, N'Đầu thu TV360 Premium 4K', 790000, 1, 790000),
(2, 10, N'Camera AI Ngoài trời Viettel 2MP', 790000, 1, 790000);  -- demo, tong = 1580000

-- Chi tiết đơn hàng 3
INSERT INTO ChiTietDonHang (MaDonHang, MaSanPham, TenSanPham, DonGia, SoLuong, ThanhTien) VALUES
(3, 9, N'Camera WiFi Trong nhà Viettel 1080P', 490000, 1, 490000),
(3, 14, N'Ổ cắm thông minh WiFi Viettel', 125000, 1, 125000);
GO

-- Đánh giá sản phẩm mẫu
INSERT INTO DanhGiaSanPham (MaSanPham, MaNguoiDung, MaDonHang, DiemDanhGia, TieuDe, NoiDung, DuocDuyet) VALUES
(2, 3, 1, 5, N'Sản phẩm tuyệt vời!', N'Modem WiFi 6 tốc độ rất ổn, phủ sóng tốt khắp nhà 3 tầng. Nhân viên lắp đặt nhanh chuyên nghiệp.', 1),
(7, 4, 2, 4, N'Đầu thu TV360 chất lượng',  N'Hình ảnh 4K sắc nét, giao diện dễ dùng. Thỉnh thoảng hơi lag khi chuyển kênh nhưng không đáng kể.', 1);
GO

-- Cập nhật điểm đánh giá sản phẩm sau khi có review
UPDATE SanPham SET DiemDanhGia = 5.00, SoLuotDanhGia = 1, SoLuongDaBan = 1 WHERE MaSanPham = 2;
UPDATE SanPham SET DiemDanhGia = 4.00, SoLuotDanhGia = 1, SoLuongDaBan = 1 WHERE MaSanPham = 7;
GO

-- ============================================================
-- TẠO INDEXES ĐỂ TỐI ƯU HIỆU NĂNG
-- ============================================================
CREATE INDEX IX_NguoiDung_SoDienThoai    ON NguoiDung(SoDienThoai);
CREATE INDEX IX_NguoiDung_Email          ON NguoiDung(Email);
CREATE INDEX IX_GoiCuoc_LoaiDichVu       ON GoiCuoc(MaLoaiDichVu);
CREATE INDEX IX_GoiCuoc_PhanLoai         ON GoiCuoc(MaPhanLoai);
CREATE INDEX IX_DangKyDichVu_SoDT        ON DangKyDichVu(SoDienThoai);
CREATE INDEX IX_DangKyDichVu_TrangThai   ON DangKyDichVu(TrangThai);
CREATE INDEX IX_DangKyDichVu_NgayDangKy  ON DangKyDichVu(NgayDangKy);
CREATE INDEX IX_HopDong_NguoiDung        ON HopDong(MaNguoiDung);
CREATE INDEX IX_HopDong_TrangThai        ON HopDong(TrangThai);
CREATE INDEX IX_HoaDon_TrangThai         ON HoaDon(TrangThai);
CREATE INDEX IX_HoaDon_ThangNam          ON HoaDon(ThangHoaDon, NamHoaDon);
CREATE INDEX IX_ThanhToan_NgayGiaoDich   ON ThanhToan(NgayGiaoDich);
CREATE INDEX IX_TichDiem_NguoiDung       ON TichDiem(MaNguoiDung);
CREATE INDEX IX_TinTuc_LoaiTinTuc        ON TinTuc(LoaiTinTuc);
CREATE INDEX IX_SanPham_DanhMuc          ON SanPham(MaDanhMuc);
CREATE INDEX IX_SanPham_TrangThai        ON SanPham(TrangThai);
CREATE INDEX IX_SanPham_NoiBat           ON SanPham(NoiBat);
CREATE INDEX IX_SanPham_GiaBan           ON SanPham(GiaBan);

CREATE INDEX IX_GoiCuoc_SanPham_Goi      ON GoiCuoc_SanPham(MaGoi);
CREATE INDEX IX_DonHang_NguoiDung        ON DonHang(MaNguoiDung);
CREATE INDEX IX_DonHang_TrangThai        ON DonHang(TrangThai);
CREATE INDEX IX_DonHang_NgayDatHang      ON DonHang(NgayDatHang);
CREATE INDEX IX_ChiTiet_DonHang          ON ChiTietDonHang(MaDonHang);
CREATE INDEX IX_ChiTiet_SanPham          ON ChiTietDonHang(MaSanPham);
CREATE INDEX IX_DanhGia_SanPham          ON DanhGiaSanPham(MaSanPham);
CREATE INDEX IX_DanhGia_DuocDuyet        ON DanhGiaSanPham(DuocDuyet);
GO

PRINT N'✅ Tạo database HeThongBanHangViettel thành công!';
PRINT N'   - 21 bảng dữ liệu đã được tạo (HinhAnhSanPham đã gộp vào SanPham)';
PRINT N'   - Dữ liệu mẫu đã được chèn vào';
PRINT N'   - Indexes đã được tối ưu';
PRINT N'';
PRINT N'   Danh sách bảng:';
PRINT N'   [Hệ thống]      VaiTro, NguoiDung, LichSuHoatDong';
PRINT N'   [Dịch vụ]       LoaiDichVu, PhanLoaiGoi, GoiCuoc, TinhNangGoi';
PRINT N'   [Đăng ký]       DangKyDichVu, HopDong, HoaDon, ThanhToan';
PRINT N'   [Sản phẩm]      DanhMucSanPham, SanPham (có HinhAnhData + LuotXem), GoiCuoc_SanPham';
PRINT N'   [Đơn hàng]      DonHang, ChiTietDonHang, DanhGiaSanPham';
PRINT N'   [Marketing]     TinTuc, KhuyenMai, TichDiem';
PRINT N'   [Vận hành]      CuaHang';
GO


-- ============================================================
-- SCRIPT CẬP NHẬT ẢNH SẢN PHẨM CAMERA
-- Cột AnhDaiDien đã có sẵn trong bảng SanPham (VARCHAR 500)
-- Chạy các lệnh UPDATE bên dưới để gán ảnh cho từng sản phẩm
-- ============================================================

-- Cách 1: Cập nhật ảnh bằng URL trực tiếp (lưu URL ảnh từ internet hoặc server)
-- UPDATE SanPham SET AnhDaiDien = 'https://example.com/anh-camera.jpg' WHERE MaSanPham_SKU = 'VT-CAM-INDOOR-01';

-- Cách 2: Cập nhật theo MaSanPham (xem MaSanPham trong bảng SanPham)
-- UPDATE SanPham SET AnhDaiDien = '/images/products/camera-wifi.jpg' WHERE MaSanPham = 9;

-- Ví dụ cập nhật hàng loạt cho tất cả Camera (MaDanhMuc = 3):
-- UPDATE SanPham
-- SET AnhDaiDien = CASE MaSanPham_SKU
--     WHEN 'VT-CAM-INDOOR-01' THEN '/images/products/cam-indoor-01.jpg'
--     WHEN 'VT-CAM-OUTDOOR-01' THEN '/images/products/cam-outdoor-01.jpg'
--     WHEN 'VT-CAM-4K-01' THEN '/images/products/cam-4k-01.jpg'
--     ELSE AnhDaiDien
-- END
-- WHERE MaDanhMuc = 3;

-- Xem tất cả sản phẩm Camera và trạng thái ảnh:
-- SELECT MaSanPham, MaSanPham_SKU, TenSanPham, AnhDaiDien
-- FROM SanPham
-- WHERE MaDanhMuc = 3
-- ORDER BY MaSanPham;

-- Đặt ảnh sản phẩm vào thư mục: images/products/ (trong thư mục gốc dự án)
-- Ví dụ: images/products/cam-wifi-01.jpg
-- Sau đó cập nhật cột AnhDaiDien = '/images/products/cam-wifi-01.jpg'
