/**
 * killport.js — Tự động giải phóng port trước khi khởi động server
 * Chạy trước npm start / npm run dev
 */
const { execSync } = require('child_process');
const PORT = process.env.PORT || 3000;

try {
  const result = execSync(`netstat -aon | findstr :${PORT}`, { encoding: 'utf8' });
  const lines = result.split('\n').filter(l => l.includes('LISTENING'));

  if (lines.length === 0) {
    console.log(`[killport] Port ${PORT} đang rảnh, sẵn sàng khởi động.`);
    process.exit(0);
  }

  lines.forEach(line => {
    const parts = line.trim().split(/\s+/);
    const pid = parts[parts.length - 1];
    if (pid && !isNaN(Number(pid)) && Number(pid) > 0) {
      try {
        execSync(`taskkill /F /PID ${pid}`, { stdio: 'ignore' });
        console.log(`[killport] Đã tắt tiến trình cũ (PID ${pid}) đang dùng port ${PORT}.`);
      } catch (e) {
        // Không kill được thì bỏ qua
      }
    }
  });

  // Đợi 500ms để OS giải phóng port
  const wait = ms => new Promise(r => setTimeout(r, ms));
  (async () => { await wait(500); process.exit(0); })();

} catch (e) {
  // Không tìm thấy tiến trình nào — port đang rảnh
  console.log(`[killport] Port ${PORT} đang rảnh.`);
  process.exit(0);
}
