(function () {
  if (window.__viettelStoreLocatorInit) return;
  window.__viettelStoreLocatorInit = true;

  var OVERPASS_ENDPOINTS = [
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter'
  ];

  var overlayEl = null;
  var statusEl = null;
  var listEl = null;

  document.addEventListener('DOMContentLoaded', function () {
    ensureModal();
    bindNearStoreLinks();
  });

  function bindNearStoreLinks() {
    var links = [];

    document.querySelectorAll('.near-store-link').forEach(function (link) {
      links.push(link);
    });

    document.querySelectorAll('.top-bar a').forEach(function (link) {
      var hasMarkerIcon = !!link.querySelector('.fa-map-marker-alt');
      var text = (link.textContent || '').trim().toLowerCase();
      if (hasMarkerIcon && text.indexOf('cua hang gan toi') >= 0) {
        links.push(link);
      }
      if (hasMarkerIcon && text.indexOf('cửa hàng gần tôi') >= 0) {
        links.push(link);
      }
    });

    links.forEach(function (link) {
      if (link.dataset.storeLocatorBound === '1') return;
      link.dataset.storeLocatorBound = '1';
      link.addEventListener('click', function (event) {
        event.preventDefault();
        openStoreLocator();
      });
    });
  }

  function ensureModal() {
    if (document.getElementById('storeLocatorOverlay')) {
      overlayEl = document.getElementById('storeLocatorOverlay');
      statusEl = document.getElementById('storeLocatorStatus');
      listEl = document.getElementById('storeLocatorList');
      return;
    }

    var wrapper = document.createElement('div');
    wrapper.innerHTML = ''
      + '<div class="store-locator-overlay" id="storeLocatorOverlay" aria-hidden="true">'
      + '  <div class="store-locator-modal" role="dialog" aria-modal="true" aria-labelledby="storeLocatorTitle">'
      + '    <div class="store-locator-header">'
      + '      <div class="store-locator-title" id="storeLocatorTitle">Cửa hàng Viettel gần bạn</div>'
      + '      <button class="store-locator-close" id="storeLocatorClose" aria-label="Đóng"><i class="fas fa-times"></i></button>'
      + '    </div>'
      + '    <div class="store-locator-body">'
      + '      <div class="store-locator-status loading" id="storeLocatorStatus">Đang lấy vị trí hiện tại...</div>'
      + '      <div class="store-locator-list" id="storeLocatorList"></div>'
      + '    </div>'
      + '  </div>'
      + '</div>';

    document.body.appendChild(wrapper.firstElementChild);

    overlayEl = document.getElementById('storeLocatorOverlay');
    statusEl = document.getElementById('storeLocatorStatus');
    listEl = document.getElementById('storeLocatorList');

    var closeBtn = document.getElementById('storeLocatorClose');
    if (closeBtn) closeBtn.addEventListener('click', closeStoreLocator);

    overlayEl.addEventListener('click', function (event) {
      if (event.target === overlayEl) closeStoreLocator();
    });

    document.addEventListener('keydown', function (event) {
      if (event.key === 'Escape' && overlayEl.classList.contains('open')) {
        closeStoreLocator();
      }
    });
  }

  function openStoreLocator() {
    ensureModal();
    overlayEl.classList.add('open');
    document.body.classList.add('store-locator-open');
    overlayEl.setAttribute('aria-hidden', 'false');

    setStatus('Đang lấy vị trí hiện tại...', 'loading');
    listEl.innerHTML = '';

    if (!navigator.geolocation) {
      setStatus('Trình duyệt không hỗ trợ định vị. Vui lòng bật GPS và thử lại.', 'error');
      return;
    }

    navigator.geolocation.getCurrentPosition(function (position) {
      var lat = position.coords.latitude;
      var lon = position.coords.longitude;
      loadNearbyStores(lat, lon);
    }, function (error) {
      var message = 'Không thể lấy vị trí hiện tại.';
      if (error && error.code === 1) {
        message = 'Bạn đã từ chối quyền vị trí. Hãy cho phép định vị để xem cửa hàng gần nhất.';
      } else if (error && error.code === 2) {
        message = 'Không xác định được vị trí. Vui lòng kiểm tra GPS hoặc mạng.';
      } else if (error && error.code === 3) {
        message = 'Hết thời gian lấy vị trí. Vui lòng thử lại.';
      }
      setStatus(message, 'error');
      renderFallbackActions();
    }, {
      enableHighAccuracy: true,
      timeout: 12000,
      maximumAge: 60000
    });
  }

  function closeStoreLocator() {
    if (!overlayEl) return;
    overlayEl.classList.remove('open');
    overlayEl.setAttribute('aria-hidden', 'true');
    document.body.classList.remove('store-locator-open');
  }

  async function loadNearbyStores(lat, lon) {
    try {
      setStatus('Đang tìm cửa hàng Viettel gần vị trí của bạn...', 'loading');
      var stores = await fetchNearbyStores(lat, lon);
      if (!stores.length) {
        setStatus('Không tìm thấy cửa hàng trong bán kính gần. Bạn có thể mở bản đồ để xem thêm.', 'error');
        renderFallbackActions(lat, lon);
        return;
      }

      setStatus('Đã tìm thấy ' + stores.length + ' cửa hàng gần nhất.', 'ok');
      renderStores(stores);
    } catch (error) {
      setStatus('Không thể tải dữ liệu cửa hàng lúc này. Vui lòng thử lại sau.', 'error');
      renderFallbackActions(lat, lon);
    }
  }

  async function fetchNearbyStores(lat, lon) {
    var radius = 12000;
    var query = ''
      + '[out:json][timeout:25];\n'
      + '(\n'
      + '  node(around:' + radius + ',' + lat + ',' + lon + ')["brand"~"Viettel",i];\n'
      + '  way(around:' + radius + ',' + lat + ',' + lon + ')["brand"~"Viettel",i];\n'
      + '  relation(around:' + radius + ',' + lat + ',' + lon + ')["brand"~"Viettel",i];\n'
      + '  node(around:' + radius + ',' + lat + ',' + lon + ')["shop"]["name"~"Viettel",i];\n'
      + '  way(around:' + radius + ',' + lat + ',' + lon + ')["shop"]["name"~"Viettel",i];\n'
      + '  relation(around:' + radius + ',' + lat + ',' + lon + ')["shop"]["name"~"Viettel",i];\n'
      + ');\n'
      + 'out center 80;';

    var result = null;

    for (var i = 0; i < OVERPASS_ENDPOINTS.length; i += 1) {
      var endpoint = OVERPASS_ENDPOINTS[i];
      try {
        var response = await fetch(endpoint, {
          method: 'POST',
          headers: {
            'Content-Type': 'text/plain; charset=UTF-8'
          },
          body: query
        });

        if (!response.ok) continue;

        var payload = await response.json();
        if (payload && Array.isArray(payload.elements)) {
          result = payload.elements;
          break;
        }
      } catch (error) {
        continue;
      }
    }

    if (!result) throw new Error('No store data');

    return normalizeStores(result, lat, lon).slice(0, 8);
  }

  function normalizeStores(elements, userLat, userLon) {
    var dedupe = new Map();

    elements.forEach(function (element) {
      var lat = element.lat || (element.center && element.center.lat);
      var lon = element.lon || (element.center && element.center.lon);
      if (typeof lat !== 'number' || typeof lon !== 'number') return;

      var tags = element.tags || {};
      var name = tags.name || tags.brand || 'Cửa hàng Viettel';
      var address = buildAddress(tags);
      var distance = haversineDistance(userLat, userLon, lat, lon);

      var key = Math.round(lat * 10000) + ':' + Math.round(lon * 10000) + ':' + String(name).toLowerCase();
      var current = dedupe.get(key);
      if (!current || distance < current.distance) {
        dedupe.set(key, {
          name: name,
          address: address,
          distance: distance,
          lat: lat,
          lon: lon
        });
      }
    });

    return Array.from(dedupe.values()).sort(function (a, b) {
      return a.distance - b.distance;
    });
  }

  function buildAddress(tags) {
    var parts = [
      tags['addr:housenumber'],
      tags['addr:street'],
      tags['addr:suburb'],
      tags['addr:district'],
      tags['addr:city']
    ].filter(Boolean);

    if (parts.length) return parts.join(', ');
    if (tags.address) return tags.address;
    if (tags['addr:full']) return tags['addr:full'];
    return 'Địa chỉ đang cập nhật';
  }

  function renderStores(stores) {
    listEl.innerHTML = stores.map(function (store) {
      var directionUrl = 'https://www.google.com/maps/dir/?api=1&destination=' + store.lat + ',' + store.lon;
      var mapUrl = 'https://www.google.com/maps/search/?api=1&query=' + store.lat + ',' + store.lon;

      return ''
        + '<div class="store-locator-item">'
        + '  <div class="store-locator-item-top">'
        + '    <div class="store-locator-name">' + escapeHtml(store.name) + '</div>'
        + '    <div class="store-locator-distance">' + formatDistance(store.distance) + '</div>'
        + '  </div>'
        + '  <div class="store-locator-address"><i class="fas fa-map-marker-alt"></i> ' + escapeHtml(store.address) + '</div>'
        + '  <div class="store-locator-actions">'
        + '    <a class="store-locator-link" target="_blank" rel="noopener noreferrer" href="' + directionUrl + '"><i class="fas fa-route"></i> Chỉ đường</a>'
        + '    <a class="store-locator-link" target="_blank" rel="noopener noreferrer" href="' + mapUrl + '"><i class="fas fa-map"></i> Xem bản đồ</a>'
        + '  </div>'
        + '</div>';
    }).join('');
  }

  function renderFallbackActions(lat, lon) {
    var url = 'https://www.google.com/maps/search/?api=1&query=' + encodeURIComponent('cua hang viettel gan day');
    if (typeof lat === 'number' && typeof lon === 'number') {
      url = 'https://www.google.com/maps/search/?api=1&query=' + encodeURIComponent('cua hang viettel gan ' + lat + ',' + lon);
    }

    listEl.innerHTML = ''
      + '<div class="store-locator-item">'
      + '  <div class="store-locator-name">Mở bản đồ để xem thêm cửa hàng Viettel</div>'
      + '  <div class="store-locator-actions">'
      + '    <a class="store-locator-link" target="_blank" rel="noopener noreferrer" href="' + url + '"><i class="fas fa-map"></i> Mở Google Maps</a>'
      + '  </div>'
      + '</div>';
  }

  function setStatus(message, type) {
    statusEl.textContent = message;
    statusEl.className = 'store-locator-status';
    if (type === 'loading') statusEl.classList.add('loading');
  }

  function formatDistance(meters) {
    if (meters < 1000) return Math.round(meters) + ' m';
    return (meters / 1000).toFixed(1) + ' km';
  }

  function haversineDistance(lat1, lon1, lat2, lon2) {
    var R = 6371000;
    var toRad = Math.PI / 180;
    var dLat = (lat2 - lat1) * toRad;
    var dLon = (lon2 - lon1) * toRad;

    var a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
      + Math.cos(lat1 * toRad) * Math.cos(lat2 * toRad)
      * Math.sin(dLon / 2) * Math.sin(dLon / 2);

    var c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }

  function escapeHtml(value) {
    return String(value)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }
})();
