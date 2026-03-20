/* =============================================
   VIETTEL TELECOM - JS MAIN
   ============================================= */

document.addEventListener('DOMContentLoaded', function () {

  // --- HEADER SCROLL ---
  const header = document.getElementById('header');
  window.addEventListener('scroll', function () {
    if (window.scrollY > 20) {
      header && header.classList.add('scrolled');
    } else {
      header && header.classList.remove('scrolled');
    }
    // Back to top
    const b2t = document.getElementById('backToTop');
    if (b2t) {
      window.scrollY > 300 ? b2t.classList.add('visible') : b2t.classList.remove('visible');
    }
  });

  // --- BACK TO TOP ---
  const b2t = document.getElementById('backToTop');
  if (b2t) b2t.addEventListener('click', () => window.scrollTo({ top: 0, behavior: 'smooth' }));

  // --- SEARCH TOGGLE ---
  const searchToggle = document.getElementById('searchToggle');
  const searchBar = document.getElementById('searchBar');
  if (searchToggle && searchBar) {
    searchToggle.addEventListener('click', function () {
      searchBar.classList.toggle('active');
      if (searchBar.classList.contains('active')) {
        document.getElementById('searchInput') && document.getElementById('searchInput').focus();
      }
    });
  }

  // --- HAMBURGER MENU ---
  const hamburger = document.getElementById('hamburger');
  const nav = document.getElementById('nav');
  if (hamburger && nav) {
    hamburger.addEventListener('click', function () {
      nav.classList.toggle('open');
      hamburger.innerHTML = nav.classList.contains('open')
        ? '<i class="fas fa-times"></i>'
        : '<i class="fas fa-bars"></i>';
    });
  }

  // --- HERO SLIDER ---
  const slides = document.querySelectorAll('.slide');
  const dots = document.querySelectorAll('.dot');
  let current = 0;
  let sliderInterval;

  function goToSlide(n) {
    slides[current] && slides[current].classList.remove('active');
    dots[current] && dots[current].classList.remove('active');
    current = (n + slides.length) % slides.length;
    slides[current] && slides[current].classList.add('active');
    dots[current] && dots[current].classList.add('active');
  }

  function startSlider() {
    sliderInterval = setInterval(() => goToSlide(current + 1), 5000);
  }
  function resetSlider() {
    clearInterval(sliderInterval);
    startSlider();
  }

  const prev = document.getElementById('prevSlide');
  const next = document.getElementById('nextSlide');
  if (prev) prev.addEventListener('click', () => { goToSlide(current - 1); resetSlider(); });
  if (next) next.addEventListener('click', () => { goToSlide(current + 1); resetSlider(); });

  dots.forEach(dot => {
    dot.addEventListener('click', function () {
      goToSlide(parseInt(this.dataset.index));
      resetSlider();
    });
  });

  if (slides.length > 0) startSlider();

  // --- PACKAGES TAB ---
  const tabBtns = document.querySelectorAll('.tab-btn');
  tabBtns.forEach(btn => {
    btn.addEventListener('click', function () {
      tabBtns.forEach(b => b.classList.remove('active'));
      this.classList.add('active');
      const tab = this.dataset.tab;
      document.querySelectorAll('.packages-grid').forEach(grid => grid.classList.add('hidden'));
      const target = document.getElementById('tab-' + tab);
      if (target) target.classList.remove('hidden');
    });
  });

  // --- PRE-SELECT PACKAGE FROM URL ---
  const urlParams = new URLSearchParams(window.location.search);
  const goiParam = urlParams.get('goi');
  const serviceParam = urlParams.get('service');
  if (goiParam) {
    const goiKey = goiParam.toUpperCase();
    const pkgInput = document.getElementById('packageInput');
    const pkgNameEl = document.querySelector('.pkg-name');
    const pkgHintEl = document.querySelector('.selected-package .pkg-hint');
    const pkgPriceEl = document.querySelector('.pkg-price');
    const pkgDetailListEl = document.getElementById('pkgDetailList');
    const serviceTypeEl = document.getElementById('serviceType');
    const registerGridEl = document.querySelector('.register-grid');
    const registerFormCardEl = document.querySelector('.register-form-card');
    const registerFormEl = document.getElementById('registerForm');
    if (pkgInput) pkgInput.value = goiKey;

    const packageData = {
      F30:    { name: 'Gói F30',         price: '170.000đ/tháng', service: 'Internet cáp quang' },
      F100:   { name: 'Gói F100',        price: '250.000đ/tháng', service: 'Internet cáp quang' },
      F200:   { name: 'Gói F200',        price: '350.000đ/tháng', service: 'Internet cáp quang' },
      G1000:  { name: 'Gói G1000',       price: '500.000đ/tháng', service: 'Internet cáp quang' },
      BIZ100: { name: 'Gói BIZ 100',     price: '450.000đ/tháng', service: 'Internet cáp quang' },
      BIZ500: { name: 'Gói BIZ 500',     price: '900.000đ/tháng', service: 'Internet cáp quang' },
      COMBO1: { name: 'Combo Internet + TV360',          price: '320.000đ/tháng', service: 'Combo Internet + TV360' },
      COMBO2: { name: 'Combo Internet + TV360 + Camera', price: '480.000đ/tháng', service: 'Combo đầy đủ (Internet + TV + Camera)' },

      SD120:   { name: 'Gói SD120',   price: '120.000đ/30 ngày', service: '5G Data di động', note: '2GB/ngày' },
      SD125T:  { name: 'Gói SD125T',  price: '125.000đ/30 ngày', service: '5G Data di động', note: '10GB/ngày' },
      '5G135': { name: 'Gói 5G135',   price: '135.000đ/30 ngày', service: '5G Data di động', note: '4GB/ngày' },
      '5G150': { name: 'Gói 5G150',   price: '150.000đ/30 ngày', service: '5G Data di động', note: '6GB/ngày' },
      '5GMAX200': { name: 'Gói 5GMAX200', price: '200.000đ/30 ngày', service: '5G Data di động', note: '8GB/ngày (ưu tiên 5G)' },

      MXH150:  { name: 'Gói MXH150',  price: '150.000đ/30 ngày', service: '5G Combo', note: '1.5GB/ngày + gọi thoại + miễn phí data MXH' },
      '5G160T': { name: 'Gói 5G160T', price: '160.000đ/30 ngày', service: '5G Combo', note: '6GB/ngày + gọi thoại' },
      '5G160B': { name: 'Gói 5G160B', price: '160.000đ/30 ngày', service: '5G Combo', note: '4GB/ngày + gọi thoại' },
      '5G180B': { name: 'Gói 5G180B', price: '180.000đ/30 ngày', service: '5G Combo', note: '6GB/ngày + gọi thoại' },
      '5G230B': { name: 'Gói 5G230B', price: '230.000đ/30 ngày', service: '5G Combo', note: '8GB/ngày + gọi thoại' },

      '5GDATA': {
        name: 'Gói 5G Data trả trước phổ biến',
        price: 'Từ 120.000đ/30 ngày',
        service: '5G Data di động',
        note: 'Danh sách đầy đủ các gói 5G Data và 5G Combo',
        groups: [
          {
            title: 'Gói 5G Data',
            items: [
              { code: 'SD120', price: '120.000đ', meta: '2GB/ngày' },
              { code: 'SD125T', price: '125.000đ', meta: '10GB/ngày' },
              { code: '5G135', price: '135.000đ', meta: '4GB/ngày' },
              { code: '5G150', price: '150.000đ', meta: '6GB/ngày' },
              { code: '5GMAX200', price: '200.000đ', meta: '8GB/ngày - tốc độ 5G ưu tiên' },
            ]
          },
          {
            title: 'Gói 5G Combo',
            items: [
              { code: 'MXH150', price: '150.000đ', meta: '1.5GB/ngày + thoại + miễn phí data MXH' },
              { code: '5G160T', price: '160.000đ', meta: '6GB/ngày + gọi nội/ngoại mạng' },
              { code: '5G160B', price: '160.000đ', meta: '4GB/ngày + gọi nội/ngoại mạng' },
              { code: '5G180B', price: '180.000đ', meta: '6GB/ngày + gọi nội/ngoại mạng' },
              { code: '5G230B', price: '230.000đ', meta: '8GB/ngày + gọi nội/ngoại mạng' },
            ]
          }
        ]
      }
    };

    const pkg = packageData[goiKey];
    if (pkg) {
      const applyPackage = function (pkgCode) {
        const selectedPkg = packageData[pkgCode];
        if (!selectedPkg) return;

        if (pkgInput) pkgInput.value = pkgCode;
        if (pkgNameEl) pkgNameEl.textContent = selectedPkg.name;
        if (pkgPriceEl) pkgPriceEl.textContent = selectedPkg.price;
        if (pkgHintEl) pkgHintEl.textContent = selectedPkg.note || 'Bạn có thể chọn gói từ trang sản phẩm';

        if (serviceTypeEl && selectedPkg.service) {
          const matchedOption = Array.from(serviceTypeEl.options).find(function (option) {
            return option.text.trim().toLowerCase() === selectedPkg.service.toLowerCase();
          });
          if (matchedOption) serviceTypeEl.value = matchedOption.value;
        }
      };

      const buildNormalDetailList = function () {
        if (!pkgDetailListEl) return;
        if (Array.isArray(pkg.groups) && pkg.groups.length > 0) {
          pkgDetailListEl.innerHTML = pkg.groups.map(function (group) {
            const rows = group.items.map(function (item) {
              return '<div class="pkg-detail-item">'
                + '<div><div class="pkg-code">' + item.code + '</div><div class="pkg-meta">' + item.meta + '</div></div>'
                + '<div class="pkg-price-mini">' + item.price + '</div>'
                + '</div>';
            }).join('');
            return '<div class="pkg-detail-group">'
              + '<div class="pkg-detail-group-title">' + group.title + '</div>'
              + rows
              + '</div>';
          }).join('');
        } else {
          pkgDetailListEl.innerHTML = '';
        }
      };

      const buildFiveGPickerList = function () {
        if (!pkgDetailListEl || !Array.isArray(pkg.groups)) return;

        pkgDetailListEl.innerHTML = pkg.groups.map(function (group) {
          const rows = group.items.map(function (item) {
            return '<button type="button" class="pkg-option" data-code="' + item.code + '">'
              + '<div class="pkg-detail-item">'
              + '<div><div class="pkg-code">' + item.code + '</div><div class="pkg-meta">' + item.meta + '</div></div>'
              + '<div class="pkg-price-mini">' + item.price + '</div>'
              + '</div>'
              + '</button>';
          }).join('');
          return '<div class="pkg-detail-group">'
            + '<div class="pkg-detail-group-title">' + group.title + '</div>'
            + rows
            + '</div>';
        }).join('');

        pkgDetailListEl.querySelectorAll('.pkg-option').forEach(function (btn) {
          btn.addEventListener('click', function () {
            const code = this.dataset.code;
            window.location.href = 'dang-ky.html?goi=' + encodeURIComponent(code);
          });
        });
      };

      const isFiveGFlow = goiKey === '5GDATA';

      if (isFiveGFlow) {
        if (pkgNameEl) pkgNameEl.textContent = 'Chưa chọn gói 5G cụ thể';
        if (pkgPriceEl) pkgPriceEl.textContent = 'Vui lòng chọn gói bên dưới';
        if (pkgHintEl) pkgHintEl.textContent = 'Bấm vào từng gói để chuyển sang form đăng ký tương ứng.';

        if (registerGridEl) registerGridEl.classList.add('only-package-picker');
        if (registerFormCardEl) registerFormCardEl.classList.add('hidden');
        if (registerFormEl) registerFormEl.classList.add('hidden');

        buildFiveGPickerList();
      } else {
        if (registerGridEl) registerGridEl.classList.remove('only-package-picker');
        if (registerFormCardEl) registerFormCardEl.classList.remove('hidden');
        if (registerFormEl) registerFormEl.classList.remove('hidden');
        applyPackage(goiKey);
        buildNormalDetailList();
      }
    }
  }

  if (!goiParam && serviceParam) {
    const serviceTypeEl = document.getElementById('serviceType');
    const pkgInput = document.getElementById('packageInput');
    const pkgNameEl = document.querySelector('.pkg-name');
    const pkgHintEl = document.querySelector('.selected-package .pkg-hint');
    const pkgPriceEl = document.querySelector('.pkg-price');

    const normalizedService = serviceParam.trim().toLowerCase();
    const serviceAliasMap = {
      internet: 'Internet cáp quang',
      tv360: 'TV360 - Truyền hình',
      camera: 'Camera giám sát',
      combo: 'Combo Internet + TV360',
      combofull: 'Combo đầy đủ (Internet + TV + Camera)',
      '5gdata': '5G Data di động',
      '5gcombo': '5G Combo'
    };

    const targetService = serviceAliasMap[normalizedService] || null;

    if (targetService && serviceTypeEl) {
      const matchedOption = Array.from(serviceTypeEl.options).find(function (option) {
        return option.text.trim().toLowerCase() === targetService.toLowerCase();
      });
      if (matchedOption) serviceTypeEl.value = matchedOption.value;
    }

    if (pkgInput) pkgInput.value = '';
    if (pkgNameEl) pkgNameEl.textContent = targetService ? 'Đăng ký ' + targetService : 'Đăng ký dịch vụ';
    if (pkgHintEl) pkgHintEl.textContent = 'Bạn có thể chọn thêm gói chi tiết khi nhân viên tư vấn liên hệ.';
    if (pkgPriceEl) pkgPriceEl.textContent = 'Giá theo gói lựa chọn và khu vực lắp đặt';
  }

  // --- REGISTRATION FORM VALIDATION ---
  const registerForm = document.getElementById('registerForm');
  if (registerForm) {
    registerForm.addEventListener('submit', function (e) {
      e.preventDefault();
      let valid = true;

      const fields = [
        { id: 'fullName',   msg: 'Vui lòng nhập họ tên' },
        { id: 'phone',      msg: 'Vui lòng nhập số điện thoại', pattern: /^(0|\+84)[0-9]{9}$/, patternMsg: 'Số điện thoại không hợp lệ' },
        { id: 'address',    msg: 'Vui lòng nhập địa chỉ lắp đặt' },
        { id: 'province',   msg: 'Vui lòng chọn tỉnh/thành phố' },
      ];

      fields.forEach(f => {
        const el = document.getElementById(f.id);
        const errEl = el && el.parentElement.querySelector('.form-error');
        const group = el && el.closest('.form-group');
        if (!el) return;

        if (!el.value.trim()) {
          group && group.classList.add('has-error');
          if (errEl) errEl.textContent = f.msg;
          valid = false;
        } else if (f.pattern && !f.pattern.test(el.value.trim())) {
          group && group.classList.add('has-error');
          if (errEl) errEl.textContent = f.patternMsg;
          valid = false;
        } else {
          group && group.classList.remove('has-error');
        }
      });

      if (valid) {
        // Simulate submission
        const btn = registerForm.querySelector('[type=submit]');
        if (btn) { btn.disabled = true; btn.textContent = 'Đang xử lý...'; }
        setTimeout(() => {
          registerForm.style.display = 'none';
          const successEl = document.getElementById('formSuccess');
          if (successEl) successEl.style.display = 'block';
        }, 1200);
      }
    });

    // Clear errors on input
    registerForm.querySelectorAll('input, select, textarea').forEach(el => {
      el.addEventListener('input', function () {
        this.closest('.form-group') && this.closest('.form-group').classList.remove('has-error');
      });
    });
  }

  // --- LOGIN FORM ---
  const loginForm = document.getElementById('loginForm');
  if (loginForm) {
    loginForm.addEventListener('submit', function (e) {
      e.preventDefault();
      const user = document.getElementById('loginUser');
      const pass = document.getElementById('loginPass');
      const msg = document.getElementById('loginMsg');
      if (!user || !pass) return;

      if (!user.value.trim() || !pass.value.trim()) {
        if (msg) { msg.textContent = 'Vui lòng nhập đầy đủ thông tin'; msg.style.color = 'var(--red)'; msg.style.display = 'block'; }
        return;
      }
      const btn = loginForm.querySelector('[type=submit]');
      if (btn) { btn.disabled = true; btn.textContent = 'Đang đăng nhập...'; }
      setTimeout(() => {
        if (msg) { msg.textContent = 'Tính năng đăng nhập sẽ sớm hoạt động trong phiên bản chính thức!'; msg.style.color = '#22c55e'; msg.style.display = 'block'; }
        if (btn) { btn.disabled = false; btn.textContent = 'Đăng nhập'; }
      }, 1000);
    });
  }

  // --- ANIMATE ON SCROLL ---
  const observer = new IntersectionObserver((entries) => {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        entry.target.style.opacity = '1';
        entry.target.style.transform = 'translateY(0)';
        observer.unobserve(entry.target);
      }
    });
  }, { threshold: 0.1 });

  // --- MODAL ĐĂNG NHẬP OTP ---
  (function () {
    var USERS = {
      '0912345678': 'AN',
      '0987654321': 'BÌNH',
      '0971234567': 'CƯỜNG',
      '0901000001': 'NHÂN VIÊN',
      '0396666112': 'THIÊN'
    };

    var overlay = document.getElementById('loginModalOverlay');
    if (!overlay) return;

    var lmPhone     = document.getElementById('lmPhone');
    var lmBtnOTP    = document.getElementById('lmBtnOTP');
    var screenPhone = document.getElementById('lmScreenPhone');
    var screenOTP   = document.getElementById('lmScreenOTP');
    var lmPhoneDisp = document.getElementById('lmPhoneDisplay');
    var otpBoxes    = document.querySelectorAll('.lm-otp-box');
    var lmResendBtn = document.getElementById('lmResend');
    var lmResendCnt = document.getElementById('lmResendCount');
    var lmExpiryEl  = document.getElementById('lmExpiry');
    var lmConfirm   = document.getElementById('lmConfirm');
    var resendTmr, expiryTmr, resendSec, expirySec;

    function openModal() {
      overlay.classList.add('open');
      document.body.style.overflow = 'hidden';
      setTimeout(function () { lmPhone && lmPhone.focus(); }, 120);
    }
    function closeModal() {
      overlay.classList.remove('open');
      document.body.style.overflow = '';
      clearInterval(resendTmr); clearInterval(expiryTmr);
      resetModal();
    }
    function resetModal() {
      screenPhone && screenPhone.classList.remove('hidden');
      screenOTP   && screenOTP.classList.add('hidden');
      if (lmPhone) lmPhone.value = '';
      if (lmBtnOTP) lmBtnOTP.disabled = true;
      otpBoxes.forEach(function (b) { b.value = ''; b.classList.remove('filled'); });
      if (lmConfirm) lmConfirm.disabled = true;
    }

    // Mở modal khi click bất kỳ nút .btn-login
    document.querySelectorAll('.btn-login').forEach(function (btn) {
      btn.addEventListener('click', function (e) { e.preventDefault(); openModal(); });
    });

    // Đóng modal
    document.querySelectorAll('#lmClose, #lmClose2').forEach(function (el) {
      el && el.addEventListener('click', closeModal);
    });
    overlay.addEventListener('click', function (e) { if (e.target === overlay) closeModal(); });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && overlay.classList.contains('open')) closeModal();
    });

    var lmBack   = document.getElementById('lmBack');
    var lmCancel = document.getElementById('lmCancel');
    if (lmBack)   lmBack.addEventListener('click',   function () { clearInterval(resendTmr); clearInterval(expiryTmr); resetModal(); });
    if (lmCancel) lmCancel.addEventListener('click', closeModal);

    // Tabs
    document.querySelectorAll('.lm-tab').forEach(function (tab) {
      tab.addEventListener('click', function () {
        document.querySelectorAll('.lm-tab').forEach(function (t) { t.classList.remove('active'); });
        this.classList.add('active');
      });
    });

    // Validate số điện thoại
    if (lmPhone) {
      lmPhone.addEventListener('input', function () {
        this.value = this.value.replace(/\D/g, '').slice(0, 11);
        if (lmBtnOTP) lmBtnOTP.disabled = this.value.length < 9;
      });
      lmPhone.addEventListener('keydown', function (e) {
        if (e.key === 'Enter' && lmBtnOTP && !lmBtnOTP.disabled) sendOTP();
      });
    }

    // Gửi OTP — gọi backend API
    function sendOTP() {
      var phone = lmPhone ? lmPhone.value.trim() : '';
      if (lmBtnOTP) { lmBtnOTP.disabled = true; lmBtnOTP.textContent = 'Đang gửi...'; }

      fetch('/api/send-otp', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ phone: phone })
      })
      .then(function (r) { return r.json(); })
      .then(function (data) {
        if (lmBtnOTP) { lmBtnOTP.disabled = false; lmBtnOTP.textContent = 'Đăng nhập bằng OTP'; }
        if (!data.success) {
          alert(data.message || 'Không thể gửi OTP, vui lòng thử lại.');
          return;
        }
        if (lmPhoneDisp) lmPhoneDisp.textContent = phone;
        screenPhone.classList.add('hidden');
        screenOTP.classList.remove('hidden');
        otpBoxes.forEach(function (b) { b.value = ''; b.classList.remove('filled'); });
        if (lmConfirm) lmConfirm.disabled = true;
        startTimers();
        setTimeout(function () { otpBoxes[0] && otpBoxes[0].focus(); }, 100);
      })
      .catch(function () {
        if (lmBtnOTP) { lmBtnOTP.disabled = false; lmBtnOTP.textContent = 'Đăng nhập bằng OTP'; }
        alert('Không thể kết nối máy chủ. Vui lòng kiểm tra server đang chạy.');
      });
    }
    if (lmBtnOTP) lmBtnOTP.addEventListener('click', sendOTP);

    // Timers
    function startTimers() {
      clearInterval(resendTmr); clearInterval(expiryTmr);
      resendSec = 60; expirySec = 299;
      if (lmResendBtn) lmResendBtn.disabled = true;
      updateResendUI(); updateExpiryUI();
      resendTmr = setInterval(function () {
        resendSec--; updateResendUI();
        if (resendSec <= 0) { clearInterval(resendTmr); if (lmResendBtn) lmResendBtn.disabled = false; if (lmResendCnt) lmResendCnt.textContent = ''; }
      }, 1000);
      expiryTmr = setInterval(function () {
        expirySec--; updateExpiryUI();
        if (expirySec <= 0) { clearInterval(expiryTmr); if (lmExpiryEl) lmExpiryEl.textContent = 'OTP đã hết hạn'; if (lmConfirm) lmConfirm.disabled = true; }
      }, 1000);
    }
    function updateResendUI() {
      if (lmResendCnt && resendSec > 0) lmResendCnt.textContent = '(' + resendSec + 's)';
    }
    function updateExpiryUI() {
      if (!lmExpiryEl) return;
      var m = Math.floor(expirySec / 60), s = expirySec % 60;
      lmExpiryEl.textContent = 'OTP hết hạn sau ' + m + ':' + (s < 10 ? '0' : '') + s;
    }

    // Gửi lại OTP — gọi backend API
    if (lmResendBtn) {
      lmResendBtn.addEventListener('click', function () {
        if (this.disabled) return;
        var phone = lmPhone ? lmPhone.value.trim() : '';
        otpBoxes.forEach(function (b) { b.value = ''; b.classList.remove('filled'); });
        if (lmConfirm) lmConfirm.disabled = true;
        fetch('/api/send-otp', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ phone: phone })
        })
        .then(function (r) { return r.json(); })
        .then(function (data) {
          if (!data.success) { alert(data.message || 'Không thể gửi lại OTP.'); return; }
          startTimers();
          setTimeout(function () { otpBoxes[0] && otpBoxes[0].focus(); }, 50);
        })
        .catch(function () { alert('Không thể kết nối máy chủ.'); });
      });
    }

    // OTP box: nhập từng ký tự, tự chuyển ô, backspace
    otpBoxes.forEach(function (box, idx) {
      box.addEventListener('input', function () {
        this.value = this.value.replace(/\D/g, '').slice(-1);
        if (this.value) { this.classList.add('filled'); if (idx < otpBoxes.length - 1) otpBoxes[idx + 1].focus(); }
        else { this.classList.remove('filled'); }
        checkOTPFull();
      });
      box.addEventListener('keydown', function (e) {
        if (e.key === 'Backspace' && !this.value && idx > 0) {
          otpBoxes[idx - 1].focus();
          otpBoxes[idx - 1].value = '';
          otpBoxes[idx - 1].classList.remove('filled');
          checkOTPFull();
        }
      });
      box.addEventListener('paste', function (e) {
        e.preventDefault();
        var text = (e.clipboardData || window.clipboardData).getData('text').replace(/\D/g, '');
        text.split('').slice(0, 4).forEach(function (ch, i) {
          if (otpBoxes[i]) { otpBoxes[i].value = ch; otpBoxes[i].classList.add('filled'); }
        });
        if (otpBoxes[Math.min(text.length, 3)]) otpBoxes[Math.min(text.length, 3)].focus();
        checkOTPFull();
      });
    });

    function checkOTPFull() {
      var all = Array.from(otpBoxes).every(function (b) { return b.value.length === 1; });
      if (lmConfirm) lmConfirm.disabled = !all || expirySec <= 0;
    }

    // Xác nhận OTP — xác thực qua backend API
    if (lmConfirm) {
      lmConfirm.addEventListener('click', function () {
        if (this.disabled) return;
        var phone = lmPhone ? lmPhone.value.trim() : '';
        var otp   = Array.from(otpBoxes).map(function (b) { return b.value; }).join('');
        var self  = this;
        self.disabled = true;
        self.textContent = 'Đang xác thực...';

        fetch('/api/verify-otp', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ phone: phone, otp: otp })
        })
        .then(function (r) { return r.json(); })
        .then(function (data) {
          if (!data.success) {
            self.disabled = false;
            self.textContent = 'Xác nhận';
            alert(data.message || 'Mã OTP không đúng, vui lòng thử lại.');
            otpBoxes.forEach(function (b) { b.value = ''; b.classList.remove('filled'); });
            otpBoxes[0] && otpBoxes[0].focus();
            checkOTPFull();
            return;
          }
          var name = USERS[phone] || formatPhoneName(phone);
          sessionStorage.setItem('vt_user', JSON.stringify({ phone: phone, name: name }));
          closeModal();
          applyLogin(name);
        })
        .catch(function () {
          self.disabled = false;
          self.textContent = 'Xác nhận';
          alert('Không thể kết nối máy chủ. Vui lòng kiểm tra server đang chạy.');
        });
      });
    }

    // Format tên từ SĐT nếu không có trong DB
    function formatPhoneName(phone) {
      return phone ? phone.slice(0, 4) + '****' : 'QUÝ KHÁCH';
    }

    // Cập nhật header sau đăng nhập
    function applyLogin(name) {
      document.querySelectorAll('.btn-login').forEach(function (btn) {
        var userEl = document.createElement('button');
        userEl.className = 'header-user';
        userEl.type = 'button';
        userEl.innerHTML = '<i class="fas fa-user-circle"></i> Xin chào, <strong>' + name.toUpperCase() + '</strong>';
        userEl.title = 'Nhấn để đăng xuất';
        userEl.addEventListener('click', function () {
          if (confirm('Bạn có muốn đăng xuất không?')) {
            sessionStorage.removeItem('vt_user');
            location.reload();
          }
        });
        btn.parentNode.replaceChild(userEl, btn);
      });
    }

    // Kiểm tra trạng thái đã đăng nhập (sessionStorage)
    var saved = sessionStorage.getItem('vt_user');
    if (saved) {
      try { applyLogin(JSON.parse(saved).name); } catch (e) {}
    }

    // Nút đăng nhập bằng mật khẩu
    var lmBtnPwd = document.getElementById('lmBtnPassword');
    if (lmBtnPwd) lmBtnPwd.addEventListener('click', function () { window.location.href = 'dang-nhap.html'; });
    var lmBtnQR = document.getElementById('lmBtnQR');
    if (lmBtnQR) lmBtnQR.addEventListener('click', function () { alert('Tính năng QR Code sẽ sớm ra mắt!'); });
  })();

  document.querySelectorAll('.category-card, .package-card, .why-card').forEach((el, i) => {
    el.style.opacity = '0';
    el.style.transform = 'translateY(30px)';
    el.style.transition = `opacity 0.5s ease ${i * 0.1}s, transform 0.5s ease ${i * 0.1}s`;
    observer.observe(el);
  });

  // --- MOBILE NAV: ACCORDION DROPDOWN ---
  if (nav) {
    // Toggle dropdown khi nhấn vào menu cha trên mobile
    nav.querySelectorAll('.has-dropdown > a').forEach(function(link) {
      link.addEventListener('click', function(e) {
        if (window.innerWidth <= 768) {
          e.preventDefault();
          const li = this.closest('.has-dropdown');
          const isActive = li.classList.contains('active');
          nav.querySelectorAll('.has-dropdown').forEach(function(item) {
            item.classList.remove('active');
          });
          if (!isActive) li.classList.add('active');
        }
      });
    });

    // Đóng nav khi chọn link dịch vụ hoặc link thường (không phải menu cha)
    nav.querySelectorAll('a').forEach(function(link) {
      link.addEventListener('click', function() {
        if (window.innerWidth <= 768 && !this.parentElement.classList.contains('has-dropdown')) {
          nav.classList.remove('open');
          nav.querySelectorAll('.has-dropdown').forEach(function(item) {
            item.classList.remove('active');
          });
          if (hamburger) hamburger.innerHTML = '<i class="fas fa-bars"></i>';
        }
      });
    });
  }

  // --- HERO SLIDER: HỖ TRỢ VUỐT CẢM ỨNG ---
  const heroSlider = document.getElementById('heroSlider');
  if (heroSlider && slides.length > 0) {
    let touchStartX = 0;
    heroSlider.addEventListener('touchstart', function(e) {
      touchStartX = e.changedTouches[0].clientX;
    }, { passive: true });
    heroSlider.addEventListener('touchend', function(e) {
      const diff = touchStartX - e.changedTouches[0].clientX;
      if (Math.abs(diff) > 40) {
        diff > 0 ? goToSlide(current + 1) : goToSlide(current - 1);
        resetSlider();
      }
    }, { passive: true });
  }

  // --- ĐÓNG NAV KHI CHẠM NGOÀI ---
  document.addEventListener('click', function(e) {
    if (nav && nav.classList.contains('open') && hamburger &&
        !nav.contains(e.target) && !hamburger.contains(e.target)) {
      nav.classList.remove('open');
      nav.querySelectorAll('.has-dropdown').forEach(function(item) {
        item.classList.remove('active');
      });
      hamburger.innerHTML = '<i class="fas fa-bars"></i>';
    }
  });

});
