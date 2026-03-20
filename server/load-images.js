/**
 * load-images.js
 * Đọc file ảnh từ thư mục images/ và lưu trực tiếp vào cột HinhAnhData trong SanPham
 * Chạy lệnh: node load-images.js
 */
require('dotenv').config();
const fs   = require('fs');
const path = require('path');
const sql  = require('mssql');

const dbConfig = {
  server:   process.env.DB_SERVER   || '127.0.0.1',
  port:     parseInt(process.env.DB_PORT || '1433'),
  database: process.env.DB_DATABASE || 'HeThongBanHangViettel',
  user:     process.env.DB_USER     || 'viettel_app',
  password: process.env.DB_PASSWORD || 'Viettel@2026!',
  options: { encrypt: false, trustServerCertificate: true, enableArithAbort: true }
};

// Bản đồ: MaSanPham_SKU → tên file ảnh trong thư mục images/
const imageMap = {
  'VT-CAM-INDOOR-1080': 'Camera H2C.jfif',
  'VT-CAM-OUTDOOR-AI':  'Camera H2C.jfif',
  'VT-CAM-4K-AI':       'Camera H2C.jfif',
  // Thêm các mapping khác khi có file ảnh tương ứng, ví dụ:
  // 'VT-WIFI6-AX1800': 'modem-wifi6.jpg',
};

const imagesDir = path.join(__dirname, '..', 'images');

async function loadImages() {
  let pool;
  try {
    pool = await sql.connect(dbConfig);
    console.log('[DB] Kết nối thành công!\n');

    for (const [sku, fileName] of Object.entries(imageMap)) {
      const filePath = path.join(imagesDir, fileName);

      if (!fs.existsSync(filePath)) {
        console.warn(`[SKIP] Không tìm thấy file: ${fileName}`);
        continue;
      }

      const buffer = fs.readFileSync(filePath);
      const result = await pool.request()
        .input('sku',  sql.VarChar(50),         sku)
        .input('data', sql.VarBinary(sql.MAX),   buffer)
        .query(`UPDATE SanPham SET HinhAnhData = @data, NgayCapNhat = GETDATE()
                WHERE MaSanPham_SKU = @sku`);

      if (result.rowsAffected[0] > 0) {
        console.log(`[OK] ${sku} ← ${fileName} (${(buffer.length / 1024).toFixed(1)} KB)`);
      } else {
        console.warn(`[MISS] SKU không tồn tại trong DB: ${sku}`);
      }
    }

    // Xác nhận
    const check = await pool.request().query(
      `SELECT MaSanPham_SKU, TenSanPham,
              AnhDaiDien,
              CASE WHEN HinhAnhData IS NOT NULL THEN CONCAT(DATALENGTH(HinhAnhData)/1024, ' KB') ELSE 'Chưa có' END AS AnhTrongDB
       FROM SanPham ORDER BY MaSanPham`
    );
    console.log('\n--- Trạng thái ảnh trong SanPham ---');
    console.table(check.recordset);

  } catch (err) {
    console.error('[LỖI]', err.message);
  } finally {
    if (pool) await pool.close();
  }
}

loadImages();
