<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.Map, swash.config.SwashConfig, swash.pesanan.Order, swash.profil.User" %>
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
    List<Order> orders = (List<Order>) request.getAttribute("orders");
    List<User> drivers = (List<User>) request.getAttribute("drivers");
    String flashSuccess = (String) session.getAttribute("flashSuccess");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");
    Integer strukId = (Integer) session.getAttribute("strukId");
    if (strukId != null) session.removeAttribute("strukId");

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
                .append("\"metode\":").append(jsStr(o.getPaymentMethod() != null ? o.getPaymentMethodLabel() : null)).append(",")
                .append("\"metodeKey\":").append(jsStr(o.getPaymentMethod())).append(",")
                .append("\"hp\":").append(jsStr(o.getEffectiveCustomerPhone())).append(",")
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
    <title>Pesanan | SWASH Admin</title>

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
                <h1>Pesanan</h1>
            </div>

            <div class="topbar-actions">
                <%@ include file="_notifications.jspf" %>
            </div>
        </header>

        <section class="welcome-section" style="display:flex;justify-content:space-between;align-items:center;gap:16px;flex-wrap:wrap">
            <div>
                <p class="welcome-label">MANAJEMEN PESANAN</p>
                <h2>Semua Pesanan</h2>
                <p>Konfirmasi pesanan baru, verifikasi berat, catat pesanan offline, dan pantau status tiap pesanan.</p>
            </div>

            <button type="button" class="no-print" id="btnOffline" style="position:relative;z-index:1;background:#fff;color:#08a5a5;border:0;border-radius:12px;padding:12px 20px;font:inherit;font-weight:700;cursor:pointer;box-shadow:0 6px 16px rgba(0,0,0,.12)">Tambah Pesanan Offline</button>
        </section>

        <section class="stats-grid">
            <article class="stat-card">
                <div class="stat-heading"><span>Total Pesanan</span></div>
                <strong class="stat-value" id="stTotal">0</strong>
                <p>Semua pesanan tercatat</p>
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
                <p>Pesanan sudah diterima</p>
            </article>
        </section>

        <section class="panel orders-panel">
            <div class="panel-heading">
                <div>
                    <span class="panel-eyebrow">DAFTAR PESANAN</span>
                    <h3>Pesanan Pelanggan</h3>
                </div>

                <div class="tool-buttons no-print">
                    <button type="button" class="btn btn-ghost btn-sm" data-export="csv" data-target=".orders-table" data-filename="swash-pesanan.csv">Ekspor CSV</button>
                    <button type="button" class="btn btn-ghost btn-sm" data-action="print">Cetak</button>
                </div>
            </div>

            <div class="od-flash<%= flashSuccess != null ? " show" : "" %>" id="odFlash"><%= esc(flashSuccess) %></div>

            <div class="od-tools">
                <div class="od-seg" role="group" aria-label="Filter status pesanan">
                    <button type="button" class="active" data-grup="semua">Semua<span class="od-count" id="cSemua"></span></button>
                    <button type="button" data-grup="tindakan">Perlu Tindakan<span class="od-count" id="cTindakan"></span></button>
                    <button type="button" data-grup="berjalan">Berjalan<span class="od-count" id="cBerjalan"></span></button>
                    <button type="button" data-grup="selesai">Selesai<span class="od-count" id="cSelesai"></span></button>
                </div>

                <select class="od-search" id="odSumber" aria-label="Filter sumber pesanan" style="max-width:170px">
                    <option value="semua">Semua sumber</option>
                    <option value="online">Online</option>
                    <option value="offline">Offline</option>
                </select>

                <input type="search" class="od-search" id="odSearch"
                       placeholder="Cari ID pesanan, pelanggan, atau layanan"
                       aria-label="Cari pesanan">
            </div>

            <div class="table-responsive">
                <table class="orders-table">
                    <thead>
                        <tr>
                            <th>ID Pesanan</th>
                            <th>Pelanggan</th>
                            <th>Layanan</th>
                            <th>Tanggal</th>
                            <th>Total</th>
                            <th>Status</th>
                            <th>Aksi</th>
                        </tr>
                    </thead>
                    <tbody id="odRows"></tbody>
                </table>
            </div>

            <p class="table-count" id="odRekap"></p>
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
var langkah = {
    waiting_acc: 'Konfirmasi',
    pickup: 'Pickup & Timbang',
    verify: 'Verifikasi',
    payment: 'Bayar',
    processing: 'Proses',
    delivery: 'Antar',
    complete: 'Selesai'
};
var driverList = <%= driversJson.toString() %>;
var hargaPerKg = { cuci_setrika: 8000, cuci_kering: 6000, setrika: 5000 };
var layananList = { cuci_setrika: 'Cuci & Setrika', cuci_kering: 'Cuci Kering', setrika: 'Setrika Saja' };
var metodeBayar = { tunai: 'Tunai', qris: 'QRIS', transfer: 'Transfer' };
var strukId = <%= strukId != null ? strukId : "null" %>;

var urlAcc = '<%= ctx %>/admin/pesanan/acc?id=__ID__';
var urlVerifikasi = '<%= ctx %>/admin/pesanan/verify?id=__ID__';
var urlTolak = '<%= ctx %>/admin/pesanan/reject?id=__ID__';
var urlKirim = '<%= ctx %>/admin/pesanan/deliver?id=__ID__';
var urlSelesai = '<%= ctx %>/admin/pesanan/finish?id=__ID__';
var urlOffline = '<%= ctx %>/admin/pesanan/offline';

var urutLangkah = Object.keys(langkah);
var filterGrup = 'semua';
var filterSumber = 'semua';
var kataKunci = '';
var aktif = null;

function esc(t) {
    var d = document.createElement('div');
    d.textContent = t == null ? '' : t;
    return d.innerHTML;
}

function rupiah(n) {
    return 'Rp' + Number(n || 0).toLocaleString('id-ID');
}

function cari(id) {
    return pesanan.find(function(p) { return p.id === id; });
}

function urlUntuk(pola, p) {
    return pola.replace('__ID__', p.dbId);
}

function kirimForm(url, fields) {
    var f = document.createElement('form');
    f.method = 'POST';
    f.action = url;

    fields = fields || {};
    Object.keys(fields).forEach(function(k) {
        var i = document.createElement('input');
        i.type = 'hidden';
        i.name = k;
        i.value = fields[k];
        f.appendChild(i);
    });

    document.body.appendChild(f);
    f.submit();
}

function opsiDriver(terpilih) {
    return driverList.map(function(d) {
        return '<option value="' + d.id + '"' + (d.id === terpilih ? ' selected' : '') + '>' + esc(d.name) + '</option>';
    }).join('');
}

function opsiMetode(terpilih) {
    return Object.keys(metodeBayar).map(function(k) {
        return '<option value="' + esc(k) + '"' + (k === terpilih ? ' selected' : '') + '>' + esc(metodeBayar[k]) + '</option>';
    }).join('');
}

function updateNotifications() {
    var notifications = pesanan.filter(function(p) {
        return statusMap[p.status] && statusMap[p.status].aksi;
    });

    var badge = document.querySelector('[data-notification-count]');
    var label = document.querySelector('[data-notification-label]');
    var list = document.querySelector('[data-notification-items]');

    if (badge) {
        badge.textContent = notifications.length;
        badge.hidden = notifications.length === 0;
    }
    if (label) label.textContent = notifications.length;
    if (list) {
        if (!notifications.length) {
            list.innerHTML = '<p class="notification-empty">Tidak ada pesanan yang perlu ditindaklanjuti.</p>';
        } else {
            list.innerHTML = notifications.map(function(p) {
                var s = statusMap[p.status];
                return '<a class="notification-item" href="<%= ctx %>/admin/pesanan">' +
                    '<span class="notification-dot"></span>' +
                    '<span><strong>' + esc(p.id) + ' \u00b7 ' + esc(p.pelanggan) +
                    '</strong><small>' + esc(s.label) + ' \u2014 ' +
                    esc(s.aksi) + '</small></span></a>';
            }).join('');
        }
    }
}

function hitung() {
    var h = { semua: pesanan.length, tindakan: 0, berjalan: 0, selesai: 0 };
    pesanan.forEach(function(p) { if (statusMap[p.status]) h[statusMap[p.status].grup]++; });

    document.getElementById('stTotal').textContent = h.semua;
    document.getElementById('stTindakan').textContent = h.tindakan;
    document.getElementById('stBerjalan').textContent = h.berjalan;
    document.getElementById('stSelesai').textContent = h.selesai;

    document.getElementById('cSemua').textContent = h.semua;
    document.getElementById('cTindakan').textContent = h.tindakan;
    document.getElementById('cBerjalan').textContent = h.berjalan;
    document.getElementById('cSelesai').textContent = h.selesai;
}

function rekap() {
    var offline = pesanan.filter(function(p) { return p.sumber === 'offline'; });
    var el = document.getElementById('odRekap');

    if (!offline.length) {
        el.textContent = 'Belum ada pesanan offline.';
        return;
    }

    var tunai = 0, nonTunai = 0, belum = 0;
    offline.forEach(function(p) {
        var total = p.total || 0;
        if (!p.lunas) belum += total;
        else if (p.metodeKey === 'tunai') tunai += total;
        else nonTunai += total;
    });

    el.textContent = 'Rekap offline (' + offline.length + ' pesanan): tunai ' + rupiah(tunai) +
        ', non-tunai ' + rupiah(nonTunai) + ', belum dibayar ' + rupiah(belum) + '.';
}

function render() {
    var q = kataKunci.toLowerCase();
    var tampil = pesanan.filter(function(p) {
        if (filterGrup !== 'semua' && statusMap[p.status].grup !== filterGrup) return false;
        if (filterSumber !== 'semua' && p.sumber !== filterSumber) return false;
        if (!q) return true;
        return (p.id + ' ' + p.pelanggan + ' ' + p.layanan + ' ' + p.sumber + ' ' + statusMap[p.status].label).toLowerCase().indexOf(q) !== -1;
    });

    var tbody = document.getElementById('odRows');
    if (!tampil.length) {
        tbody.innerHTML = '<tr><td colspan="7" class="od-empty">Tidak ada pesanan yang cocok.</td></tr>';
        return;
    }

    tbody.innerHTML = tampil.map(function(p) {
        var s = statusMap[p.status];
        var offline = p.sumber === 'offline';
        var aksi = s.aksi
            ? '<button type="button" class="od-btn" data-aksi="' + p.status + '" data-id="' + esc(p.id) + '">' + esc(s.aksi) + '</button>'
            : '';

        if (p.status === 'processing') {
            aksi = offline
                ? '<button type="button" class="od-btn" data-selesai="' + esc(p.id) + '">Selesai</button>'
                : '<button type="button" class="od-btn" data-kirim="' + esc(p.id) + '">Kirim Antar</button>';
        }

        var jenis = offline
            ? 'Offline \u00b7 ' + (p.metode || '-') + (p.lunas ? '' : ' \u00b7 Belum lunas')
            : p.jenis;

        return '<tr>' +
            '<td class="order-id">' + esc(p.id) + '</td>' +
            '<td>' + esc(p.pelanggan) + '<span class="od-type">' + esc(jenis) + '</span></td>' +
            '<td>' + esc(p.layanan) + '</td>' +
            '<td>' + esc(p.tanggal) + '</td>' +
            '<td>' + (p.total ? rupiah(p.total) : '\u2014') + '</td>' +
            '<td><span class="order-status ' + s.class + '">' + esc(s.label) + '</span></td>' +
            '<td><div class="od-actions">' + aksi +
            '<button type="button" class="od-btn ghost" data-detail="' + esc(p.id) + '">Detail</button></div></td>' +
            '</tr>';
    }).join('');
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
    aktif = null;
}

function printStruk(o) {
    var w = window.open('', '_blank', 'width=360,height=560');
    if (!w) return;
    w.document.write(
        '<title>Struk ' + esc(o.id) + '</title>' +
        '<body style="font-family:monospace;font-size:13px;padding:16px">' +
        '<h3 style="margin:0">SWASH Laundry Service</h3>' +
        '<p>' + esc(o.tanggal) + '<br>' + esc(o.id) + '</p><hr>' +
        '<p>Pelanggan: ' + esc(o.pelanggan) + '<br>HP: ' + esc(o.hp || '-') + '</p>' +
        '<p>' + esc(o.layanan) + '<br>' + esc(o.berat) + ' kg x ' + rupiah(hargaPerKg[o.layananKey] || 0) + '</p><hr>' +
        '<p><strong>Total: ' + rupiah(o.total) + '</strong><br>' +
        esc(o.metode || '-') + ' - ' + (o.lunas ? 'Lunas' : 'Bayar saat ambil') + '</p>' +
        '<p>Terima kasih.</p></body>'
    );
    w.document.close();
    w.focus();
    w.print();
}

function bukaDetail(id) {
    var p = cari(id);
    if (!p) return;
    aktif = p;

    var s = statusMap[p.status];
    var idx = urutLangkah.indexOf(p.status);
    var offline = p.sumber === 'offline';

    var steps = urutLangkah.map(function(k, i) {
        var cls = i < idx ? 'done' : (i === idx ? 'now' : '');
        return '<div class="od-step ' + cls + '"><i></i>' + esc(langkah[k]) + '</div>';
    }).join('');

    var tambahan = offline
        ? '<dt>Sumber</dt><dd>Offline (kasir)</dd>' +
          '<dt>No. HP</dt><dd>' + (p.hp ? esc(p.hp) : '\u2014') + '</dd>' +
          '<dt>Pembayaran</dt><dd>' + esc(p.metode || '-') + ' \u00b7 ' + (p.lunas ? 'Lunas' : 'Belum lunas') + '</dd>'
        : '';

    var beratDriver = (!offline && p.beratDriver != null && p.beratDriver !== p.berat)
        ? '<dt>Berat driver</dt><dd>' + esc(p.beratDriver) + ' kg</dd>'
        : '';

    var struk = offline ? '<button type="button" class="od-btn ghost lg" id="btnStruk">Cetak Struk</button>' : '';

    tampilkanModal(
        '<h3 id="odTitle">' + esc(p.id) + '</h3>' +
        '<span class="od-sub">' + esc(p.pelanggan) + ' \u00b7 ' + esc(offline ? 'Offline' : p.jenis) + '</span>' +
        '<div class="od-steps">' + steps + '</div>' +
        '<dl class="od-detail">' +
        '<dt>Layanan</dt><dd>' + esc(p.layanan) + '</dd>' +
        '<dt>Tanggal</dt><dd>' + esc(p.tanggal) + '</dd>' +
        '<dt>Jadwal</dt><dd>' + (p.jadwal ? esc(p.jadwal) : '\u2014') + '</dd>' +
        '<dt>Driver</dt><dd>' + (p.driver ? esc(p.driver) : '\u2014') + '</dd>' +
        '<dt>Berat</dt><dd>' + (p.berat ? esc(p.berat) + ' kg' : '\u2014') + '</dd>' +
        beratDriver +
        '<dt>Total</dt><dd>' + (p.total ? rupiah(p.total) : '\u2014') + '</dd>' +
        '<dt>Status</dt><dd>' + esc(s.label) + '</dd>' +
        tambahan +
        '</dl>' +
        '<div class="od-foot">' + struk +
        '<button type="button" class="od-btn ghost lg" data-tutup="1">Tutup</button>' +
        '</div>'
    );
}

function bukaAcc(id) {
    var p = cari(id);
    if (!p) return;
    aktif = p;

    tampilkanModal(
        '<h3 id="odTitle">ACC &amp; Atur Jam</h3>' +
        '<span class="od-sub">' + esc(p.id) + ' \u00b7 ' + esc(p.pelanggan) + ' \u00b7 ' + esc(p.layanan) + '</span>' +
        '<div class="od-row2 od-space-top">' +
        '<div class="od-field"><label for="mJam">Jam pickup</label>' +
        '<input id="mJam" type="time" value="' + esc(p.jam) + '"></div>' +
        '<div class="od-field"><label for="mDriver">Driver</label>' +
        '<select id="mDriver">' + opsiDriver(p.driverId) + '</select></div>' +
        '</div>' +
        '<div class="od-foot">' +
        '<button type="button" class="od-btn ghost lg" data-tutup="1">Batal</button>' +
        '<button type="button" class="od-btn lg" id="btnAcc">ACC Pesanan</button>' +
        '</div>'
    );
}

function simpanAcc() {
    var jam = document.getElementById('mJam').value;
    if (!jam) { alert('Isi jam pickup terlebih dahulu.'); return; }
    kirimForm(urlUntuk(urlAcc, aktif), { jam: jam, driver_id: document.getElementById('mDriver').value });
}

function bukaVerifikasi(id) {
    var p = cari(id);
    if (!p) return;
    aktif = p;
    var beratDriver = p.beratDriver != null ? p.beratDriver : p.berat;

    tampilkanModal(
        '<h3 id="odTitle">Verifikasi Berat</h3>' +
        '<span class="od-sub">' + esc(p.id) + ' \u00b7 ' + esc(p.pelanggan) + ' \u00b7 ' + esc(p.layanan) + '</span>' +
        '<p class="od-sub od-space-top">Berat diajukan driver: <strong>' + esc(beratDriver) + ' kg</strong>' +
        ' \u00b7 Driver: ' + esc(p.driver || 'Belum ditentukan') + '</p>' +
        '<div class="od-row2">' +
        '<div class="od-field"><label for="vBerat">Berat final (kg)</label>' +
        '<input id="vBerat" type="number" min="0.1" max="100" step="0.1" value="' + esc(p.berat || 1) + '"></div>' +
        '<div class="od-field"><label>Total tagihan</label>' +
        '<strong id="vTotal">' + rupiah(p.total) + '</strong></div>' +
        '</div>' +
        '<p class="od-sub">Koreksi berat kalau ada yang tidak wajar. Harga dihitung ulang otomatis. Setelah diverifikasi, tagihan dikirim ke customer.</p>' +
        '<div class="od-foot">' +
        '<button type="button" class="od-btn ghost lg" data-tutup="1">Batal</button>' +
        '<button type="button" class="od-btn ghost lg" id="btnTolak">Tolak, timbang ulang</button>' +
        '<button type="button" class="od-btn lg" id="btnVerifikasi">Verifikasi</button>' +
        '</div>'
    );
    hitungVerifikasi();
}

function hitungVerifikasi() {
    var kg = parseFloat(document.getElementById('vBerat').value) || 0;
    var harga = hargaPerKg[aktif.layananKey] || 0;
    document.getElementById('vTotal').textContent = rupiah(Math.round(kg * harga));
    return kg;
}

function simpanVerifikasi() {
    var kg = hitungVerifikasi();
    if (kg <= 0 || kg > 100) { alert('Isi berat final antara 0,1 dan 100 kg.'); return; }
    kirimForm(urlUntuk(urlVerifikasi, aktif), { weight: kg });
}

function bukaKirim(id) {
    var p = cari(id);
    if (!p) return;
    aktif = p;

    tampilkanModal(
        '<h3 id="odTitle">Kirim untuk Diantar</h3>' +
        '<span class="od-sub">' + esc(p.id) + ' \u00b7 ' + esc(p.pelanggan) + ' \u00b7 ' + esc(p.layanan) + '</span>' +
        '<div class="od-field od-space-top"><label for="mDriver">Driver pengantar</label>' +
        '<select id="mDriver">' + opsiDriver(p.driverId) + '</select></div>' +
        '<div class="od-foot">' +
        '<button type="button" class="od-btn ghost lg" data-tutup="1">Batal</button>' +
        '<button type="button" class="od-btn lg" id="btnKirim">Kirim ke Driver</button>' +
        '</div>'
    );
}

function bukaBayar(p) {
    aktif = p;
    tampilkanModal(
        '<h3 id="odTitle">Pelunasan &amp; Selesai</h3>' +
        '<span class="od-sub">' + esc(p.id) + ' \u00b7 ' + esc(p.pelanggan) + ' \u00b7 ' + rupiah(p.total) + '</span>' +
        '<div class="od-field od-space-top"><label for="mMetode">Dibayar dengan</label>' +
        '<select id="mMetode">' + opsiMetode(p.metodeKey) + '</select></div>' +
        '<div class="od-foot">' +
        '<button type="button" class="od-btn ghost lg" data-tutup="1">Batal</button>' +
        '<button type="button" class="od-btn lg" id="btnBayar">Terima Pembayaran</button>' +
        '</div>'
    );
}

function bukaOffline() {
    aktif = null;
    var layananOpsi = Object.keys(layananList).map(function(k) {
        return '<option value="' + esc(k) + '">' + esc(layananList[k]) + ' (' + rupiah(hargaPerKg[k]) + '/kg)</option>';
    }).join('');

    tampilkanModal(
        '<h3 id="odTitle">Tambah Pesanan Offline</h3>' +
        '<span class="od-sub">Pelanggan datang ke toko, cucian ditimbang langsung.</span>' +
        '<div class="od-row2 od-space-top">' +
        '<div class="od-field"><label for="fNama">Nama pelanggan</label><input id="fNama" type="text"></div>' +
        '<div class="od-field"><label for="fHp">No. HP (opsional)</label><input id="fHp" type="tel"></div>' +
        '</div>' +
        '<div class="od-row2">' +
        '<div class="od-field"><label for="fLayanan">Layanan</label><select id="fLayanan">' + layananOpsi + '</select></div>' +
        '<div class="od-field"><label for="fBerat">Berat (kg)</label><input id="fBerat" type="number" min="0.1" step="0.1"></div>' +
        '</div>' +
        '<div class="od-row2">' +
        '<div class="od-field"><label for="fMetode">Metode bayar</label><select id="fMetode">' + opsiMetode('tunai') + '</select></div>' +
        '<div class="od-field"><label for="fBayar">Status bayar</label><select id="fBayar">' +
        '<option value="1">Lunas sekarang</option><option value="0">Bayar saat ambil</option></select></div>' +
        '</div>' +
        '<div class="od-foot">' +
        '<strong id="fTotal" style="margin-right:auto">Rp0</strong>' +
        '<button type="button" class="od-btn ghost lg" data-tutup="1">Batal</button>' +
        '<button type="button" class="od-btn lg" id="btnSimpanOffline">Simpan Pesanan</button>' +
        '</div>'
    );
    document.getElementById('fNama').focus();
}

function totalOffline() {
    var kg = parseFloat(document.getElementById('fBerat').value) || 0;
    var harga = hargaPerKg[document.getElementById('fLayanan').value] || 0;
    var total = Math.round(kg * harga);
    document.getElementById('fTotal').textContent = rupiah(total);
    return { kg: kg, total: total };
}

function simpanOffline() {
    var nama = document.getElementById('fNama').value.trim();
    var hitungan = totalOffline();
    if (!nama || hitungan.kg <= 0) { alert('Isi nama pelanggan dan berat cucian terlebih dahulu.'); return; }

    kirimForm(urlOffline, {
        nama: nama,
        hp: document.getElementById('fHp').value.trim(),
        service: document.getElementById('fLayanan').value,
        berat: hitungan.kg,
        metode: document.getElementById('fMetode').value,
        lunas: document.getElementById('fBayar').value
    });
}

document.getElementById('odRows').addEventListener('click', function(e) {
    var b = e.target.closest('button');
    if (!b) return;

    if (b.dataset.detail) bukaDetail(b.dataset.detail);
    else if (b.dataset.aksi === 'waiting_acc') bukaAcc(b.dataset.id);
    else if (b.dataset.aksi === 'verify') bukaVerifikasi(b.dataset.id);
    else if (b.dataset.kirim) bukaKirim(b.dataset.kirim);
    else if (b.dataset.selesai) {
        var p = cari(b.dataset.selesai);
        if (p.lunas) kirimForm(urlUntuk(urlSelesai, p));
        else bukaBayar(p);
    }
});

document.getElementById('odModal').addEventListener('click', function(e) {
    var id = e.target.id;
    if (e.target === this || e.target.dataset.tutup) tutupModal();
    else if (id === 'btnAcc') simpanAcc();
    else if (id === 'btnVerifikasi') simpanVerifikasi();
    else if (id === 'btnTolak') kirimForm(urlUntuk(urlTolak, aktif));
    else if (id === 'btnKirim') kirimForm(urlUntuk(urlKirim, aktif), { driver_id: document.getElementById('mDriver').value });
    else if (id === 'btnBayar') kirimForm(urlUntuk(urlSelesai, aktif), { metode: document.getElementById('mMetode').value });
    else if (id === 'btnSimpanOffline') simpanOffline();
    else if (id === 'btnStruk') printStruk(aktif);
});

['input', 'change'].forEach(function(ev) {
    document.getElementById('odModal').addEventListener(ev, function(e) {
        if (e.target.id === 'fBerat' || e.target.id === 'fLayanan') totalOffline();
        else if (e.target.id === 'vBerat') hitungVerifikasi();
    });
});

document.getElementById('btnOffline').addEventListener('click', bukaOffline);
document.addEventListener('keydown', function(e) { if (e.key === 'Escape') tutupModal(); });

document.querySelectorAll('.od-seg button').forEach(function(b) {
    b.addEventListener('click', function() {
        filterGrup = b.dataset.grup;
        document.querySelectorAll('.od-seg button').forEach(function(x) { x.classList.toggle('active', x === b); });
        render();
    });
});

document.getElementById('odSumber').addEventListener('change', function() { filterSumber = this.value; render(); });
document.getElementById('odSearch').addEventListener('input', function() { kataKunci = this.value; render(); });

setTimeout(function() { document.getElementById('odFlash').classList.remove('show'); }, 4000);

hitung();
render();
rekap();
updateNotifications();

if (strukId) {
    var baru = pesanan.find(function(p) { return p.dbId === strukId; });
    if (baru) bukaDetail(baru.id);
}
</script>

<script src="<%= ctx %>/js/admin.js"></script>
</body>
</html>
