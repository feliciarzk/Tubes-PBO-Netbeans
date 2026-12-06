(function () {
    var script = document.currentScript;
    var ctx = script ? script.getAttribute('data-ctx') || '' : '';
    var KEY = 'swash.driver.settings';
    var DEFAULTS = { share: true, markers: true, follow: true };
    var TEXT = {
        active: 'Lokasi aktif dan dikirim ke admin',
        searching: 'Mencari lokasi...',
        off: 'Lokasi tidak dibagikan',
        denied: 'Izin lokasi ditolak browser',
        error: 'Lokasi gagal diambil',
        unsupported: 'Browser tidak mendukung lokasi'
    };
    var listeners = [];
    var last = null;
    var watchId = null;
    var lastSent = 0;

    function settings() {
        try {
            return Object.assign({}, DEFAULTS, JSON.parse(localStorage.getItem(KEY) || '{}'));
        } catch (e) {
            return Object.assign({}, DEFAULTS);
        }
    }

    function store(s) {
        try { localStorage.setItem(KEY, JSON.stringify(s)); } catch (e) {}
    }

    function status(state) {
        document.querySelectorAll('[data-track-status]').forEach(function (el) {
            el.dataset.state = state;
            el.textContent = TEXT[state];
        });
        var on = state === 'active' || state === 'searching';
        document.querySelectorAll('.state-dot').forEach(function (d) { d.classList.toggle('is-on', on); });
        document.querySelectorAll('[data-online-label]').forEach(function (el) {
            el.textContent = settings().share ? 'Online' : 'Offline';
        });
    }

    function kirim(pos) {
        var now = Date.now();
        if (now - lastSent < 20000) { return; }
        lastSent = now;
        fetch(ctx + '/driver/lokasi', {
            method: 'POST',
            credentials: 'same-origin',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: 'lat=' + pos.lat + '&lng=' + pos.lng
        }).catch(function () {});
    }

    function sync() {
        if (watchId !== null && navigator.geolocation) {
            navigator.geolocation.clearWatch(watchId);
            watchId = null;
        }
        if (!settings().share) { status('off'); return; }
        if (!navigator.geolocation) { status('unsupported'); return; }
        status(last ? 'active' : 'searching');
        watchId = navigator.geolocation.watchPosition(function (p) {
            last = { lat: p.coords.latitude, lng: p.coords.longitude };
            status('active');
            kirim(last);
            listeners.forEach(function (fn) { fn(last.lat, last.lng); });
        }, function (err) {
            status(err.code === 1 ? 'denied' : 'error');
        }, { enableHighAccuracy: true, maximumAge: 10000, timeout: 20000 });
    }

    function isiSwitch() {
        var s = settings();
        document.querySelectorAll('[data-setting]').forEach(function (el) { el.checked = !!s[el.dataset.setting]; });
    }

    document.querySelectorAll('[data-setting]').forEach(function (el) {
        el.addEventListener('change', function () {
            var s = settings();
            s[el.dataset.setting] = el.checked;
            store(s);
            if (el.dataset.setting === 'share') { sync(); }
        });
    });

    document.querySelectorAll('[data-reset]').forEach(function (el) {
        el.addEventListener('click', function (e) {
            e.preventDefault();
            store(DEFAULTS);
            isiSwitch();
            sync();
        });
    });

    window.SwashDriver = {
        settings: settings,
        position: function () { return last; },
        onPosition: function (fn) {
            listeners.push(fn);
            if (last) { fn(last.lat, last.lng); }
        }
    };

    isiSwitch();
    sync();
})();
