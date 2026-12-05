<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, swash.pesanan.Order, swash.profil.User" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    private String jsStr(String s) {
        if (s == null) return "null";
        return "\"" + s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", "") + "\"";
    }
%>
<%
    String ctx = request.getContextPath();
    User adm = (User) session.getAttribute("user");
    List<Order> orders = (List<Order>) request.getAttribute("orders");
    List<User> drivers = (List<User>) request.getAttribute("drivers");
    String flashSuccess = (String) session.getAttribute("flashSuccess");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");

    StringBuilder ordersJson = new StringBuilder("[");
    if (orders != null) {
        for (int i = 0; i < orders.size(); i++) {
            Order o = orders.get(i);
            if (i > 0) ordersJson.append(",");
            boolean offline = "offline".equals(o.getSource());
            String jamRaw = (o.getPickupTime() != null && !o.getPickupTime().trim().isEmpty()) ? o.getPickupTime().split("\\s+")[0] : null;
            String jamInput = jamRaw != null ? jamRaw.replace(".", ":") : "09:00";
            String jadwal = (o.getDriverId() != null && !"selesai".equals(o.getStatus())) ? jamRaw : null;
            String tgl = o.getCreatedAt() != null ? o.getCreatedAt().substring(0, Math.min(10, o.getCreatedAt().length())) : "-";
            ordersJson.append("{")
                .append("\"dbId\":").append(o.getId()).append(",")
                .append("\"id\":").append(jsStr(o.getCode())).append(",")
                .append("\"pelanggan\":").append(jsStr(o.getCustomerLabel())).append(",")
                .append("\"jenis\":").append(jsStr(offline ? "Offline" : o.getDeliveryLabel())).append(",")
                .append("\"layanan\":").append(jsStr(o.getServiceName())).append(",")
                .append("\"layananKey\":").append(jsStr(o.getService())).append(",")
                .append("\"tanggal\":").append(jsStr(tgl)).append(",")
                .append("\"berat\":").append(o.getWeight() != null ? o.getWeight() : "null").append(",")
                .append("\"beratDriver\":").append(o.getDriverWeight() != null ? o.getDriverWeight() : "null").append(",")
                .append("\"total\":").append(o.getPrice() != null ? o.getPrice() : "null").append(",")
                .append("\"driver\":").append(jsStr(o.getJoinedDriverName())).append(",")
                .append("\"driverId\":").append(o.getDriverId() != null ? o.getDriverId() : "null").append(",")
                .append("\"jadwal\":").append(jsStr(jadwal)).append(",")
                .append("\"jam\":").append(jsStr(jamInput)).append(",")
                .append("\"status\":").append(jsStr(o.getAdminKey())).append(",")
                .append("\"sumber\":").append(jsStr(o.getSource())).append(",")
                .append("\"lunas\":").append("paid".equals(o.getPaymentState()))
                .append("}");
        }
    }
    ordersJson.append("]");

    StringBuilder driversJson = new StringBuilder("[");
    if (drivers != null) {
        for (int i = 0; i < drivers.size(); i++) {
            User d = drivers.get(i);
            if (i > 0) driversJson.append(",");
            driversJson.append("{\"id\":").append(d.getId()).append(",\"name\":").append(jsStr(d.getName())).append("}");
        }
    }
    driversJson.append("]");
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard Admin | SWASH</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
</head>

<body>
<div class="admin-layout">

    <%@ include file="_nav.jspf" %>

    <main class="admin-main">

        <header class="admin-topbar">
            <div>
                <span class="topbar-label">SWASH / ADMIN</span>
                <h1>Dashboard</h1>
            </div>

            <div class="topbar-actions">
                <details class="notification-menu" id="notifMenu">
                    <summary class="icon-button" aria-label="Lihat notifikasi" title="Notifikasi">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
                             stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M18 8a6 6 0 0 0-12 0c0 7-3 9-3 9h18s-3-2-3-9"/>
                            <path d="M10 21h4"/>
                        </svg>
                        <span class="notif-count" data-notification-count hidden>0</span>
                    </summary>

                    <div class="notification-dropdown">
                        <div class="notification-heading">
                            <strong>Notifikasi</strong>
                            <span><span data-notification-label>0</span> perlu tindakan</span>
                        </div>

                        <div data-notification-items></div>

                        <a class="notification-footer" href="<%= ctx %>/admin/pesanan">
                            Lihat semua pesanan
                        </a>
                    </div>
                </details>
            </div>
        </header>

        <section class="welcome-section">
            <div>
                <p class="welcome-label">SELAMAT DATANG</p>
                <h2>Halo, <%= esc(adm != null ? adm.getName() : "Admin") %>.</h2>
                <p id="welcomeText"></p>
            </div>
            <a href="<%= ctx %>/admin/pesanan" class="primary-button">Lihat Pesanan</a>
        </section>

        <section class="stats-grid">
            <article class="stat-card">
                <div class="stat-heading"><span>Total Pesanan</span></div>
                <strong class="stat-value" id="stTotal">0</strong>
                <p>Seluruh pesanan tercatat</p>
            </article>

            <article class="stat-card">
                <div class="stat-heading"><span>Perlu Tindakan</span></div>
                <strong class="stat-value" id="stTindakan">0</strong>
                <p>Konfirmasi pesanan dan verifikasi berat</p>
            </article>

            <article class="stat-card">
                <div class="stat-heading"><span>Sedang Berjalan</span></div>
                <strong class="stat-value" id="stBerjalan">0</strong>
                <p>Pickup, bayar, proses, dan antar</p>
            </article>

            <article class="stat-card">
                <div class="stat-heading"><span>Selesai</span></div>
                <strong class="stat-value" id="stSelesai">0</strong>
                <p>Pesanan telah selesai</p>
            </article>
        </section>

        <div class="od-flash<%= flashSuccess != null ? " show" : "" %>" id="odFlash"><%= esc(flashSuccess) %></div>

        <section class="dashboard-grid" id="perlu-tindakan">

            <article class="panel">
                <div class="panel-heading">
                    <div>
                        <span class="panel-eyebrow">ANTRIAN</span>
                        <h3>Perlu Tindakan</h3>
                    </div>
                    <a href="<%= ctx %>/admin/pesanan" class="text-action">Semua Pesanan</a>
                </div>

                <div class="table-responsive">
                    <table class="orders-table compact">
                        <thead>
                            <tr>
                                <th>Pesanan</th>
                                <th>Pelanggan</th>
                                <th>Jenis</th>
                                <th>Status</th>
                                <th>Aksi</th>
                            </tr>
                        </thead>
                        <tbody id="antrianRows"></tbody>
                    </table>
                </div>
            </article>

            <article class="panel">
                <div class="panel-heading">
                    <div>
                        <span class="panel-eyebrow">HARI INI</span>
                        <h3>Jadwal Driver</h3>
                    </div>
                    <a href="<%= ctx %>/admin/jadwal-pickup" class="text-action">Semua</a>
                </div>

                <div class="schedule-list" id="jadwalList"></div>
            </article>

        </section>

        <section class="dashboard-grid" id="ringkasan">

            <article class="panel orders-panel" id="pesanan-terbaru">
                <div class="panel-heading orders-heading">
                    <div>
                        <span class="panel-eyebrow">AKTIVITAS TERBARU</span>
                        <h3>Pesanan Terbaru</h3>
                    </div>
                    <a href="<%= ctx %>/admin/pesanan" class="text-action">Semua Pesanan</a>
                </div>

                <div class="table-responsive">
                    <table class="orders-table">
                        <thead>
                            <tr>
                                <th>ID Pesanan</th>
                                <th>Pelanggan</th>
                                <th>Layanan</th>
                                <th>Jadwal</th>
                                <th>Total</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody id="terbaruRows"></tbody>
                    </table>
                </div>
            </article>

            <article class="panel status-panel">
                <div class="panel-heading">
                    <div>
                        <span class="panel-eyebrow">STATUS</span>
                        <h3>Status Pesanan</h3>
                    </div>
                </div>

                <div class="sc">
                    <div class="sc-donut" id="scDonut" role="img" aria-label="Grafik status pesanan">
                        <div class="sc-center">
                            <strong id="scTotal">0</strong>
                            <span>pesanan</span>
                        </div>
                    </div>

                    <ul class="sc-legend" id="scLegend"></ul>
                </div>
            </article>

        </section>

        <footer class="admin-footer">
            <span>SWASH Laundry Service</span>
            <span>Panel Administrasi</span>
        </footer>

    </main>
</div>

<div class="od-modal" id="odModal" aria-hidden="true">
    <div class="od-dialog" role="dialog" aria-modal="true"
         aria-labelledby="odTitle" id="odDialog"></div>
</div>

<script>
var pesanan = <%= ordersJson.toString() %>;
var statusMap = {
    waiting_acc: { label: 'Perlu Konfirmasi', class: 'status-waiting', grup: 'tindakan', aksi: 'ACC & Atur Jam' },
    verify:      { label: 'Perlu Verifikasi', class: 'status-waiting', grup: 'tindakan', aksi: 'Verifikasi Berat' },
    pickup:      { label: 'Menunggu Pickup', class: 'status-scheduled', grup: 'berjalan', aksi: null },
    payment:     { label: 'Menunggu Pembayaran', class: 'status-payment', grup: 'berjalan', aksi: null },
    processing:  { label: 'Diproses', class: 'status-processing', grup: 'berjalan', aksi: null },
    delivery:    { label: 'Dalam Pengantaran', class: 'status-onway', grup: 'berjalan', aksi: null },
    complete:    { label: 'Selesai', class: 'status-complete', grup: 'selesai', aksi: null }
};
var driverList = <%= driversJson.toString() %>;
var urlAcc = '<%= ctx %>/admin/pesanan/acc?id=__ID__';
var urlVerifikasi = '<%= ctx %>/admin/pesanan/verify?id=__ID__';
var urlTolak = '<%= ctx %>/admin/pesanan/reject?id=__ID__';

var kelompok = [
    { label: 'Menunggu', status: ['waiting_acc', 'verify', 'pickup', 'payment'], warna: '#e3a21a' },
    { label: 'Diproses', status: ['processing'], warna: '#3d6fd1' },
    { label: 'Dalam Pengantaran', status: ['delivery'], warna: '#7a5bd0' },
    { label: 'Selesai', status: ['complete'], warna: '#17a673' }
];

function esc(t) {
    var d = document.createElement('div');
    d.textContent = t == null ? '' : t;
    return d.innerHTML;
}

function rupiah(n) {
    return 'Rp' + Number(n).toLocaleString('id-ID');
}

function inisial(nama) {
    return (nama || '-').split(' ').map(function(w) { return w.charAt(0); }).join('');
}

function cari(id) {
    return pesanan.find(function(p) { return p.id === id; });
}

function perluTindakan() {
    return pesanan.filter(function(p) { return statusMap[p.status] && statusMap[p.status].aksi; });
}

function badge(p) {
    var s = statusMap[p.status] || statusMap.waiting_acc;
    return '<span class="order-status ' + s.class + '">' + esc(s.label) + '</span>';
}

function renderStat() {
    var h = { tindakan: 0, berjalan: 0, selesai: 0 };
    pesanan.forEach(function(p) { if (statusMap[p.status]) h[statusMap[p.status].grup]++; });

    document.getElementById('stTotal').textContent = pesanan.length;
    document.getElementById('stTindakan').textContent = h.tindakan;
    document.getElementById('stBerjalan').textContent = h.berjalan;
    document.getElementById('stSelesai').textContent = h.selesai;

    document.getElementById('welcomeText').textContent = h.tindakan > 0
        ? 'Ada ' + h.tindakan + ' pesanan yang perlu ditindaklanjuti.'
        : 'Semua pesanan sudah ditangani.';
}

function renderNotifikasi() {
    var daftar = perluTindakan();
    var badgeEl = document.querySelector('[data-notification-count]');
    var label = document.querySelector('[data-notification-label]');
    var list = document.querySelector('[data-notification-items]');

    badgeEl.textContent = daftar.length;
    badgeEl.hidden = daftar.length === 0;
    label.textContent = daftar.length;

    list.innerHTML = daftar.length
        ? daftar.map(function(p) {
            var s = statusMap[p.status];
            return '<a class="notification-item" href="#" data-aksi="' + p.status +
                '" data-id="' + esc(p.id) + '">' +
                '<span class="notification-dot"></span>' +
                '<span><strong>' + esc(p.id) + ' \u00b7 ' + esc(p.pelanggan) + '</strong>' +
                '<small>' + esc(s.label) + ' \u2014 ' + esc(s.aksi) + '</small></span></a>';
        }).join('')
        : '<p class="notification-empty">Tidak ada pesanan yang perlu ditindaklanjuti.</p>';
}

function renderAntrian() {
    var daftar = perluTindakan();
    var tbody = document.getElementById('antrianRows');

    tbody.innerHTML = daftar.length
        ? daftar.map(function(p) {
            return '<tr>' +
                '<td class="order-id">' + esc(p.id) + '</td>' +
                '<td>' + esc(p.pelanggan) + '</td>' +
                '<td>' + esc(p.jenis) + '</td>' +
                '<td>' + badge(p) + '</td>' +
                '<td><button type="button" class="od-btn" data-aksi="' + p.status +
                '" data-id="' + esc(p.id) + '">' + esc(statusMap[p.status].aksi) + '</button></td>' +
                '</tr>';
        }).join('')
        : '<tr><td colspan="5">Tidak ada pesanan yang perlu ditindaklanjuti.</td></tr>';
}

function renderJadwal() {
    var daftar = pesanan
        .filter(function(p) { return p.jadwal; })
        .sort(function(a, b) { return a.jadwal.localeCompare(b.jadwal); })
        .slice(0, 3);

    document.getElementById('jadwalList').innerHTML = daftar.length
        ? daftar.map(function(p) {
            return '<div class="schedule-item">' +
                '<span class="schedule-time">' + esc(p.jadwal) + '</span>' +
                '<div><strong>' + esc(p.jenis) + ' \u00b7 ' + esc(p.pelanggan) + '</strong>' +
                '<small>Driver: ' + esc(p.driver || 'Belum ditentukan') + '</small></div></div>';
        }).join('')
        : '<p>Belum ada jadwal driver.</p>';
}

function renderTerbaru() {
    document.getElementById('terbaruRows').innerHTML = pesanan.slice(0, 5).map(function(p) {
        return '<tr>' +
            '<td class="order-id">' + esc(p.id) + '</td>' +
            '<td><div class="customer-cell"><span class="customer-avatar">' +
            esc(inisial(p.pelanggan)) + '</span><span>' + esc(p.pelanggan) + '</span></div></td>' +
            '<td>' + esc(p.layanan) + '</td>' +
            '<td>' + esc(p.tanggal) + '</td>' +
            '<td>' + (p.total ? rupiah(p.total) : '\u2014') + '</td>' +
            '<td>' + badge(p) + '</td>' +
            '</tr>';
    }).join('');
}

function renderGrafik() {
    var total = pesanan.length;
    var jumlah = kelompok.map(function(k) {
        return pesanan.filter(function(p) { return k.status.indexOf(p.status) !== -1; }).length;
    });

    var terpakai = 0, stops = [];
    jumlah.forEach(function(n, i) {
        if (!n) return;
        var dari = terpakai / total * 360;
        terpakai += n;
        var sampai = terpakai / total * 360;
        stops.push(kelompok[i].warna + ' ' + dari + 'deg ' + sampai + 'deg');
    });

    document.getElementById('scDonut').style.background =
        stops.length ? 'conic-gradient(' + stops.join(', ') + ')' : '#e4ecee';
    document.getElementById('scTotal').textContent = total;

    document.getElementById('scLegend').innerHTML = kelompok.map(function(k, i) {
        var persen = total ? Math.round(jumlah[i] / total * 100) : 0;
        return '<li>' +
            '<span class="sc-dot" style="background:' + k.warna + '"></span>' +
            '<span class="sc-name">' + esc(k.label) + '</span>' +
            '<strong>' + jumlah[i] + '</strong>' +
            '<small>' + persen + '%</small>' +
            '</li>';
    }).join('');
}

function renderSemua() {
    renderStat();
    renderNotifikasi();
    renderAntrian();
    renderJadwal();
    renderTerbaru();
    renderGrafik();
}

function tampilkanModal(html) {
    document.getElementById('odDialog').innerHTML = html;
    var m = document.getElementById('odModal');
    m.classList.add('open');
    m.setAttribute('aria-hidden', 'false');
}

function tutupModal() {
    var m = document.getElementById('odModal');
    m.classList.remove('open');
    m.setAttribute('aria-hidden', 'true');
}

function bukaAcc(id) {
    var p = cari(id);
    if (!p) return;

    var opsi = driverList.map(function(d) {
        return '<option value="' + d.id + '">' + esc(d.name) + '</option>';
    }).join('');

    tampilkanModal(
        '<h3 id="odTitle">ACC &amp; Atur Jam</h3>' +
        '<span class="od-sub">' + esc(p.id) + ' \u00b7 ' + esc(p.pelanggan) + ' \u00b7 ' + esc(p.layanan) + '</span>' +
        '<form method="POST" action="' + urlAcc.replace('__ID__', p.dbId) + '">' +
        '<div class="od-row2 od-space-top">' +
        '<div class="od-field"><label for="mJam">Jam pickup</label>' +
        '<input id="mJam" name="jam" type="time" value="' + esc(p.jam) + '" required></div>' +
        '<div class="od-field"><label for="mDriver">Driver</label>' +
        '<select id="mDriver" name="driver_id" required>' + opsi + '</select></div>' +
        '</div>' +
        '<div class="od-foot">' +
        '<button type="button" class="od-btn ghost lg" data-tutup="1">Batal</button>' +
        '<button type="submit" class="od-btn lg">ACC Pesanan</button>' +
        '</div></form>'
    );
}

function bukaVerifikasi(id) {
    var p = cari(id);
    if (!p) return;

    tampilkanModal(
        '<h3 id="odTitle">Verifikasi Berat</h3>' +
        '<span class="od-sub">' + esc(p.id) + ' \u00b7 ' + esc(p.pelanggan) + ' \u00b7 ' + esc(p.layanan) + '</span>' +
        '<p class="od-sub od-space-top">Berat diajukan driver: <strong>' + esc(p.berat) + ' kg</strong>' +
        ' \u00b7 Total tagihan: <strong>' + (p.total ? rupiah(p.total) : '\u2014') + '</strong></p>' +
        '<p class="od-sub">Driver: ' + esc(p.driver || 'Belum ditentukan') + '. Setelah diverifikasi, tagihan dikirim ke customer.</p>' +
        '<div class="od-foot">' +
        '<button type="button" class="od-btn ghost lg" data-tutup="1">Batal</button>' +
        '<form method="POST" action="' + urlTolak.replace('__ID__', p.dbId) + '" style="margin:0">' +
        '<button type="submit" class="od-btn ghost lg">Tolak, timbang ulang</button></form>' +
        '<form method="POST" action="' + urlVerifikasi.replace('__ID__', p.dbId) + '" style="margin:0">' +
        '<button type="submit" class="od-btn lg">Verifikasi</button></form>' +
        '</div>'
    );
}

document.addEventListener('click', function(e) {
    var el = e.target.closest('[data-aksi]');
    if (!el) return;

    e.preventDefault();
    document.getElementById('notifMenu').removeAttribute('open');

    if (el.dataset.aksi === 'waiting_acc') bukaAcc(el.dataset.id);
    else if (el.dataset.aksi === 'verify') bukaVerifikasi(el.dataset.id);
});

document.getElementById('odModal').addEventListener('click', function(e) {
    if (e.target === this || e.target.dataset.tutup) tutupModal();
});

document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') tutupModal();
});

setTimeout(function() {
    document.getElementById('odFlash').classList.remove('show');
}, 4000);

renderSemua();
</script>

<script src="<%= ctx %>/js/admin.js"></script>
</body>
</html>
