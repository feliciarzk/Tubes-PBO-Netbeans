// Menggambar peta untuk setiap elemen [data-map]; isinya daftar {lat, lng, jenis, label}.
document.querySelectorAll('[data-map]').forEach(function (el) {
    if (!window.L) {
        el.textContent = 'Peta tidak bisa dimuat. Periksa koneksi internet.';
        return;
    }
    var titik = JSON.parse(el.dataset.map);
    var peta = L.map(el, { scrollWheelZoom: false }).setView([-7.2900, 112.7350], 12);
    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', { maxZoom: 19, attribution: '&copy; OpenStreetMap' }).addTo(peta);
    titik.forEach(function (t) {
        var label = document.createElement('span');
        label.textContent = t.label;
        L.marker([t.lat, t.lng], { icon: L.divIcon({ className: '', html: '<span class="map-pin map-pin-' + t.jenis + '"></span>', iconSize: [22, 22], iconAnchor: [11, 11] }) })
            .addTo(peta)
            .bindTooltip(label, { permanent: true, direction: 'top', offset: [0, -10] });
    });
    if (titik.length > 1) {
        peta.fitBounds(titik.map(function (t) { return [t.lat, t.lng]; }), { padding: [60, 60] });
    } else if (titik.length === 1) {
        peta.setView([titik[0].lat, titik[0].lng], 14);
    }
});
