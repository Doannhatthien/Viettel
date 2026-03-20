require('dotenv').config();
const express = require('express');
const cors    = require('cors');
const axios   = require('axios');
const path    = require('path');
const fs      = require('fs');
const sql     = require('mssql');
const multer  = require('multer');

// Multer: lưu ảnh vào bộ nhớ (buffer) để ghi vào DB
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 10 * 1024 * 1024 }, // tối đa 10MB
  fileFilter: (req, file, cb) => {
    if (/^image\//i.test(file.mimetype)) cb(null, true);
    else cb(new Error('Chỉ chấp nhận file ảnh.'));
  }
});

const app = express();
app.use(cors());
app.use(express.json());

// Phục vụ file tĩnh từ thư mục gốc
app.use(express.static(path.join(__dirname, '..')));

// -------------------------------------------------------
// Kết nối SQL Server
// -------------------------------------------------------
const dbConfig = {
  server:   process.env.DB_SERVER   || '127.0.0.1',
  port:     parseInt(process.env.DB_PORT || '1433'),
  database: process.env.DB_DATABASE || 'HeThongBanHangViettel',
  user:     process.env.DB_USER     || 'viettel_app',
  password: process.env.DB_PASSWORD || 'Viettel@2026!',
  options: {
    encrypt:                false,
    trustServerCertificate: true,
    enableArithAbort:       true
  }
};

let dbPool = null;
async function getDB() {
  if (!dbPool) {
    try {
      dbPool = await sql.connect(dbConfig);
      console.log('[DB] Kết nối SQL Server thành công!');
    } catch (err) {
      console.error('[DB] Lỗi kết nối:', err.message);
      throw err;
    }
  }
  return dbPool;
}

// -------------------------------------------------------
// GET /api/san-pham/camera
// Trả về tất cả sản phẩm thuộc danh mục Camera (MaDanhMuc = 3)
// -------------------------------------------------------
app.get('/api/san-pham/camera', async (req, res) => {
  try {
    const db = await getDB();
    const result = await db.request().query(`
      SELECT
        sp.MaSanPham,
        sp.MaSanPham_SKU,
        sp.TenSanPham,
        sp.MoTaNgan,
        sp.MoTaDayDu,
        sp.ThongSoKyThuat,
        sp.GiaBan,
        sp.GiaKhuyenMai,
        sp.AnhDaiDien,
        CASE WHEN sp.HinhAnhData IS NOT NULL THEN 1 ELSE 0 END AS CoAnhTrongDB,
        sp.ThuongHieu,
        sp.XuatXu,
        sp.BaoHanhThang,
        sp.SoLuongTon,
        sp.SoLuongDaBan,
        sp.DiemDanhGia,
        sp.SoLuotDanhGia,
        sp.LuotXem,
        sp.NoiBat,
        dm.TenDanhMuc
      FROM SanPham sp
      INNER JOIN DanhMucSanPham dm ON sp.MaDanhMuc = dm.MaDanhMuc
      WHERE sp.MaDanhMuc = 3
        AND sp.TrangThai = 1
      ORDER BY sp.ThuTuHienThi, sp.MaSanPham
    `);
    res.json({ success: true, data: result.recordset });
  } catch (err) {
    console.error('[DB] Lỗi truy vấn camera:', err.message);
    res.status(500).json({ success: false, message: 'Lỗi kết nối cơ sở dữ liệu.', error: err.message });
  }
});

// -------------------------------------------------------
// GET /api/san-pham/tv360
// Trả về sản phẩm Đầu thu TV360 (MaDanhMuc = 2)
// -------------------------------------------------------
app.get('/api/san-pham/tv360', async (req, res) => {
  try {
    const db = await getDB();
    const result = await db.request().query(`
      SELECT
        sp.MaSanPham, sp.MaSanPham_SKU, sp.TenSanPham, sp.MoTaNgan, sp.MoTaDayDu,
        sp.ThongSoKyThuat, sp.GiaBan, sp.GiaKhuyenMai, sp.AnhDaiDien,
        CASE WHEN sp.HinhAnhData IS NOT NULL THEN 1 ELSE 0 END AS CoAnhTrongDB,
        sp.ThuongHieu, sp.XuatXu, sp.BaoHanhThang, sp.SoLuongTon,
        sp.SoLuongDaBan, sp.DiemDanhGia, sp.SoLuotDanhGia, sp.LuotXem, sp.NoiBat,
        dm.TenDanhMuc
      FROM SanPham sp
      INNER JOIN DanhMucSanPham dm ON sp.MaDanhMuc = dm.MaDanhMuc
      WHERE sp.MaDanhMuc = 2 AND sp.TrangThai = 1
      ORDER BY sp.ThuTuHienThi, sp.MaSanPham
    `);
    res.json({ success: true, data: result.recordset });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Lỗi kết nối cơ sở dữ liệu.', error: err.message });
  }
});

// -------------------------------------------------------
// GET /api/goi-cuoc/combo
// Trả về danh sách gói Combo (MaPhanLoai = 3) kèm tính năng
// -------------------------------------------------------
app.get('/api/goi-cuoc/combo', async (req, res) => {
  try {
    const db = await getDB();
    const goiResult = await db.request().query(`
      SELECT g.MaGoi, g.MaGoi_Code, g.TenGoi, g.LoaiGoi, g.GiaThang, g.GiaKhuyenMai,
             g.TocDoTaiXuong, g.TocDoTaiLen, g.MoTaNgan, g.NoiBat, g.NhanHieu,
             g.ThuTuHienThi
      FROM GoiCuoc g
      WHERE g.MaPhanLoai = 3 AND g.TrangThai = 1
      ORDER BY g.ThuTuHienThi, g.MaGoi
    `);
    const tinhNangResult = await db.request().query(`
      SELECT t.MaGoi, t.NoiDung, t.CoHo, t.ThuTu
      FROM TinhNangGoi t
      INNER JOIN GoiCuoc g ON t.MaGoi = g.MaGoi
      WHERE g.MaPhanLoai = 3 AND g.TrangThai = 1
      ORDER BY t.MaGoi, t.ThuTu
    `);
    // Gắn tính năng vào gói
    const tnMap = {};
    tinhNangResult.recordset.forEach(t => {
      if (!tnMap[t.MaGoi]) tnMap[t.MaGoi] = [];
      tnMap[t.MaGoi].push({ noiDung: t.NoiDung, coHo: t.CoHo });
    });
    const data = goiResult.recordset.map(g => ({ ...g, TinhNang: tnMap[g.MaGoi] || [] }));
    res.json({ success: true, data });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Lỗi kết nối cơ sở dữ liệu.', error: err.message });
  }
});

// -------------------------------------------------------
// GET /api/san-pham/:id  — Chi tiết 1 sản phẩm (không trả HinhAnhData binary)
// -------------------------------------------------------
app.get('/api/san-pham/:id', async (req, res) => {
  const id = parseInt(req.params.id, 10);
  if (isNaN(id)) return res.status(400).json({ success: false, message: 'ID không hợp lệ.' });
  try {
    const db = await getDB();
    const result = await db.request()
      .input('id', sql.Int, id)
      .query(`SELECT MaSanPham, MaDanhMuc, MaSanPham_SKU, TenSanPham, MoTaNgan, MoTaDayDu,
                     ThongSoKyThuat, GiaBan, GiaKhuyenMai, AnhDaiDien,
                     CASE WHEN HinhAnhData IS NOT NULL THEN 1 ELSE 0 END AS CoAnhTrongDB,
                     ThuongHieu, XuatXu, BaoHanhThang, SoLuongTon, SoLuongDaBan,
                     DiemDanhGia, SoLuotDanhGia, LuotXem, NoiBat, TrangThai
              FROM SanPham WHERE MaSanPham = @id`);
    if (!result.recordset.length)
      return res.status(404).json({ success: false, message: 'Không tìm thấy sản phẩm.' });
    res.json({ success: true, data: result.recordset[0] });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Lỗi cơ sở dữ liệu.', error: err.message });
  }
});

// -------------------------------------------------------
// GET /api/hinh-anh/sanpham/:id
// Trả ảnh nhị phân từ cột HinhAnhData trong SanPham
// Nếu không có trong DB, chuyển hướng về đường dẫn AnhDaiDien
// -------------------------------------------------------
app.get('/api/hinh-anh/sanpham/:id', async (req, res) => {
  const id = parseInt(req.params.id, 10);
  if (isNaN(id)) return res.status(400).send('ID không hợp lệ.');
  try {
    const db = await getDB();
    const result = await db.request()
      .input('id', sql.Int, id)
      .query(`SELECT HinhAnhData, AnhDaiDien FROM SanPham WHERE MaSanPham = @id`);
    if (!result.recordset.length) return res.status(404).send('Không tìm thấy sản phẩm.');

    const row = result.recordset[0];

    // Ưu tiên ảnh lưu trong DB
    if (row.HinhAnhData) {
      const buf = Buffer.isBuffer(row.HinhAnhData) ? row.HinhAnhData : Buffer.from(row.HinhAnhData);
      // Phát hiện MIME type từ magic bytes
      let mime = 'image/jpeg';
      if (buf[0] === 0x89 && buf[1] === 0x50) mime = 'image/png';
      else if (buf[0] === 0x47 && buf[1] === 0x49) mime = 'image/gif';
      else if (buf[0] === 0x52 && buf[1] === 0x49) mime = 'image/webp';
      res.set('Content-Type', mime);
      res.set('Cache-Control', 'public, max-age=86400');
      return res.send(buf);
    }

    // Không có trong DB — thử phục vụ từ filesystem
    if (row.AnhDaiDien) {
      const filePath = path.join(__dirname, '..', row.AnhDaiDien);
      if (fs.existsSync(filePath)) return res.sendFile(filePath);
    }

    // Trả placeholder
    res.redirect('/images/placeholder.jpg');
  } catch (err) {
    res.status(500).send('Lỗi máy chủ.');
  }
});

// -------------------------------------------------------
// POST /api/san-pham/upload-hinh
// Body: multipart/form-data — field "sku" + field "hinh" (file ảnh)
// Lưu ảnh vào cột HinhAnhData của SanPham
// -------------------------------------------------------
app.post('/api/san-pham/upload-hinh', upload.single('hinh'), async (req, res) => {
  if (!req.file) return res.status(400).json({ success: false, message: 'Không có file ảnh.' });
  const sku = (req.body.sku || '').trim();
  if (!sku) return res.status(400).json({ success: false, message: 'Thiếu mã SKU sản phẩm.' });
  try {
    const db = await getDB();
    const result = await db.request()
      .input('sku', sql.VarChar(50), sku)
      .input('data', sql.VarBinary(sql.MAX), req.file.buffer)
      .query(`UPDATE SanPham SET HinhAnhData = @data, NgayCapNhat = GETDATE()
              WHERE MaSanPham_SKU = @sku`);
    if (result.rowsAffected[0] === 0)
      return res.status(404).json({ success: false, message: 'Không tìm thấy sản phẩm với SKU này.' });
    res.json({ success: true, message: `Đã lưu ảnh vào DB cho sản phẩm ${sku}.` });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Lỗi lưu ảnh.', error: err.message });
  }
});

// -------------------------------------------------------
// POST /api/san-pham/:id/luot-xem  — Tăng lượt xem
// -------------------------------------------------------
app.post('/api/san-pham/:id/luot-xem', async (req, res) => {
  const id = parseInt(req.params.id, 10);
  if (isNaN(id)) return res.status(400).json({ success: false, message: 'ID không hợp lệ.' });
  try {
    const db = await getDB();
    await db.request()
      .input('id', sql.Int, id)
      .query(`UPDATE SanPham SET LuotXem = LuotXem + 1 WHERE MaSanPham = @id`);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ success: false });
  }
});

// -------------------------------------------------------
// Lưu OTP tạm thời trong bộ nhớ
// Key: số điện thoại  →  Value: { otp, expiresAt, attempts }
// -------------------------------------------------------
const otpStore = new Map();

const OTP_TTL_MS      = 5 * 60 * 1000; // 5 phút
const MAX_ATTEMPTS    = 5;              // Số lần nhập sai tối đa
const RESEND_COOLDOWN = 60 * 1000;     // 60 giây giữa các lần gửi lại

// Tạo mã OTP 4 chữ số ngẫu nhiên
function generateOTP() {
  return String(Math.floor(1000 + Math.random() * 9000));
}

// Kiểm tra định dạng số điện thoại Việt Nam
function isValidPhone(phone) {
  return /^(0[3-9]\d{8})$/.test(phone);
}

// -------------------------------------------------------
// Gửi SMS qua ESMS.vn
// -------------------------------------------------------
async function sendSMSviaESMS(phone, otp) {
  const { ESMS_API_KEY, ESMS_SECRET_KEY, ESMS_BRANDNAME } = process.env;

  const content = `[Viettel] Ma OTP cua ban la: ${otp}. Co hieu luc trong 5 phut. Khong cung cap ma nay cho bat ky ai.`;

  const response = await axios.post(
    'https://rest.esms.vn/MainService.svc/json/SendMultipleMessage_V4_post_json/',
    {
      ApiKey:    ESMS_API_KEY,
      Content:   content,
      Phone:     phone,
      SecretKey: ESMS_SECRET_KEY,
      SmsType:   '2',
      Brandname: ESMS_BRANDNAME || 'Viettel',
      IsUnicode: '0'
    }
  );
  return response.data;
}

// -------------------------------------------------------
// Gửi SMS qua SpeedSMS (tùy chọn thay thế)
// -------------------------------------------------------
async function sendSMSviaSpeedSMS(phone, otp) {
  const content = `[Viettel] Ma OTP cua ban la: ${otp}. Co hieu luc trong 5 phut.`;

  const response = await axios.post(
    'https://api.speedsms.vn/index.php/sms/send',
    {
      to:      [phone],
      content: content,
      sms_type: 2,
      sender:  process.env.SPEEDSMS_SENDER || ''
    },
    {
      headers: {
        Authorization: 'Bearer ' + process.env.SPEEDSMS_TOKEN,
        'Content-Type': 'application/json'
      }
    }
  );
  return response.data;
}

// -------------------------------------------------------
// POST /api/send-otp
// Body: { phone: "0912345678" }
// -------------------------------------------------------
app.post('/api/send-otp', async (req, res) => {
  const { phone } = req.body;

  if (!phone || !isValidPhone(phone)) {
    return res.status(400).json({ success: false, message: 'Số điện thoại không hợp lệ.' });
  }

  // Kiểm tra cooldown gửi lại
  const existing = otpStore.get(phone);
  if (existing && Date.now() - existing.sentAt < RESEND_COOLDOWN) {
    const wait = Math.ceil((RESEND_COOLDOWN - (Date.now() - existing.sentAt)) / 1000);
    return res.status(429).json({ success: false, message: `Vui lòng chờ ${wait}s trước khi gửi lại.` });
  }

  const otp = generateOTP();
  otpStore.set(phone, {
    otp,
    sentAt:    Date.now(),
    expiresAt: Date.now() + OTP_TTL_MS,
    attempts:  0
  });

  // Chọn cổng SMS để gửi
  const useESMS      = process.env.ESMS_API_KEY && process.env.ESMS_SECRET_KEY;
  const useSpeedSMS  = process.env.SPEEDSMS_TOKEN;

  if (useESMS || useSpeedSMS) {
    try {
      let result;
      if (useESMS)     result = await sendSMSviaESMS(phone, otp);
      else             result = await sendSMSviaSpeedSMS(phone, otp);
      console.log(`[OTP] Phản hồi từ ESMS:`, JSON.stringify(result));
      // Kiểm tra mã lỗi ESMS: CodeResult = 100 là thành công
      if (result && result.CodeResult && result.CodeResult !== '100') {
        console.error(`[OTP] ESMS lỗi - CodeResult: ${result.CodeResult}, Message: ${result.ErrorMessage || result.Message || ''}`);
        console.log(`[DEV] OTP cho ${phone}: ${otp}`);
      } else {
        console.log(`[OTP] Đã gửi SMS thành công đến ${phone}`);
      }
    } catch (err) {
      console.error('[OTP] Lỗi gửi SMS:', err.message);
      // Vẫn tiếp tục, log OTP để debug
      console.log(`[DEV] OTP cho ${phone}: ${otp}`);
    }
  } else {
    // Chế độ phát triển: không có SMS API, hiển thị OTP trong console
    console.log(`\n========================================`);
    console.log(`[DEV MODE] OTP cho số ${phone}: ${otp}`);
    console.log(`========================================\n`);
  }

  res.json({ success: true, message: 'OTP đã được gửi đến số điện thoại của bạn.' });
});

// -------------------------------------------------------
// POST /api/verify-otp
// Body: { phone: "0912345678", otp: "1234" }
// -------------------------------------------------------
app.post('/api/verify-otp', (req, res) => {
  const { phone, otp } = req.body;

  if (!phone || !otp) {
    return res.status(400).json({ success: false, message: 'Thiếu thông tin xác thực.' });
  }

  const record = otpStore.get(phone);

  if (!record) {
    return res.status(400).json({ success: false, message: 'OTP không tồn tại hoặc đã hết hạn. Vui lòng gửi lại.' });
  }

  if (Date.now() > record.expiresAt) {
    otpStore.delete(phone);
    return res.status(400).json({ success: false, message: 'OTP đã hết hạn. Vui lòng gửi lại.' });
  }

  record.attempts++;

  if (record.attempts > MAX_ATTEMPTS) {
    otpStore.delete(phone);
    return res.status(429).json({ success: false, message: 'Nhập sai quá nhiều lần. Vui lòng gửi lại OTP.' });
  }

  if (record.otp !== String(otp)) {
    const remaining = MAX_ATTEMPTS - record.attempts;
    return res.status(400).json({
      success: false,
      message: `Mã OTP không đúng. Còn ${remaining} lần thử.`
    });
  }

  // OTP đúng — xóa khỏi store để không dùng lại được
  otpStore.delete(phone);
  console.log(`[OTP] Xác thực thành công cho số ${phone}`);

  res.json({ success: true, message: 'Xác thực thành công.' });
});

// -------------------------------------------------------
// Khởi động server
// -------------------------------------------------------
const os   = require('os');
const PORT = process.env.PORT || 3000;

function getLocalIP() {
  const interfaces = os.networkInterfaces();
  for (const name of Object.keys(interfaces)) {
    for (const iface of interfaces[name]) {
      if (iface.family === 'IPv4' && !iface.internal) {
        return iface.address;
      }
    }
  }
  return 'localhost';
}

app.listen(PORT, '0.0.0.0', () => {
  const localIP = getLocalIP();
  console.log(`\n✅  Server đang chạy!`);
  console.log(`💻  Trên máy này:        http://localhost:${PORT}`);
  console.log(`📱  Từ thiết bị khác:    http://${localIP}:${PORT}`);
  console.log(`\n🔗  Chia sẻ link này cho điện thoại / máy tính khác (cùng mạng WiFi):`);
  console.log(`    http://${localIP}:${PORT}/index.html\n`);
  if (!process.env.ESMS_API_KEY && !process.env.SPEEDSMS_TOKEN) {
    console.log(`⚠️   CẢNH BÁO: Chưa cấu hình SMS API.`);
    console.log(`    OTP sẽ chỉ hiển thị trong cửa sổ terminal này (DEV MODE).`);
    console.log(`    Xem file server/.env để cấu hình gửi SMS thật.\n`);
  }
});
