<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.ArrayList, java.util.LinkedHashMap, java.util.List, java.util.Map, swash.config.SwashConfig, swash.pesanan.Order, swash.profil.User" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    User cust = (User) session.getAttribute("user");
    String name = (cust != null && cust.getName() != null && !cust.getName().trim().isEmpty()) ? cust.getName() : "Pelanggan";
    String firstName = name.trim().split("\\s+")[0];

    List<Order> allOrders = (List<Order>) request.getAttribute("orders");
    if (allOrders == null) allOrders = new ArrayList<>();
    List<Order> aktif = new ArrayList<>();
    for (Order o : allOrders) {
        if (!"selesai".equals(o.getStatus())) aktif.add(o);
    }

    String flashSuccess = (String) session.getAttribute("flashSuccess");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");

    Order latest = !aktif.isEmpty() ? aktif.get(0) : (!allOrders.isEmpty() ? allOrders.get(0) : null);

    String kode = latest != null ? latest.getCode() : "SW-00128";
    String layanan = latest != null ? latest.getServiceName() : "Cuci & Setrika";
    String tipe = latest != null ? latest.getDeliveryLabel() : "Antar Jemput";
    String tanggal = (latest != null && latest.getPickupDate() != null) ? latest.getPickupDate() : "Selasa, 17 Nov 2026";
    String jam = (latest != null && latest.getPickupTime() != null) ? latest.getPickupTime() + " WIB" : "09.00\u201310.00 WIB";
    String alamat = (latest != null && latest.getAddress() != null) ? latest.getAddress() : "Jl. Contoh No. 12, Kel. Contoh";
    double beratVal = (latest != null && latest.getWeight() != null) ? latest.getWeight() : 3.5;
    int tagihanVal = (latest != null && latest.getPrice() != null) ? latest.getPrice() : 35000;
    String jadwal = tanggal + " \u00b7 " + jam;
    String kg = String.format(new java.util.Locale("id", "ID"), "%.1f kg", beratVal);

    String[] steps = {"Dipesan", "Dijadwalkan", "Penjemputan", "Pembayaran", "Diproses", "Pengantaran", "Selesai"};
    String stKey = latest != null ? latest.getStatus() : "menunggu_pembayaran";
    String reqStatus = request.getParameter("status");
    if (reqStatus != null && !reqStatus.trim().isEmpty()) stKey = reqStatus;

    int stepIndex = 3;
    String stLabel = "Menunggu Pembayaran";
    String stClass = "status-payment";
    String stHint = "Cucian sudah ditimbang. Bayar untuk mulai diproses, diantar 1 hari setelah pembayaran.";
    if ("menunggu_konfirmasi".equals(stKey)) {
        stepIndex = 0; stLabel = "Menunggu Konfirmasi"; stClass = "status-waiting"; stHint = "Pesananmu sedang dicek admin.";
    } else if ("menunggu_pickup".equals(stKey) || "dijadwalkan".equals(stKey)) {
        stepIndex = 1; stLabel = "Dijadwalkan"; stClass = "status-scheduled"; stHint = "Jadwal dikonfirmasi. Siapkan cucianmu.";
    } else if ("driver_menuju".equals(stKey)) {
        stepIndex = 2; stLabel = "Driver Menuju Lokasi"; stClass = "status-onway"; stHint = "Driver sedang menuju lokasimu.";
    } else if ("menunggu_pembayaran".equals(stKey)) {
        stepIndex = 3; stLabel = "Menunggu Pembayaran"; stClass = "status-payment"; stHint = "Cucian sudah ditimbang. Bayar untuk mulai diproses, diantar 1 hari setelah pembayaran.";
    } else if ("diproses".equals(stKey)) {
        stepIndex = 4; stLabel = "Diproses"; stClass = "status-processing"; stHint = "Cucianmu sedang dikerjakan.";
    } else if ("diantar".equals(stKey) || "dalam_pengantaran".equals(stKey)) {
        stepIndex = 5; stLabel = "Dalam Pengantaran"; stClass = "status-delivery"; stHint = "Driver sedang mengantar cucianmu.";
    } else if ("selesai".equals(stKey)) {
        stepIndex = 7; stLabel = "Selesai"; stClass = "status-complete"; stHint = "Pesanan selesai. Terima kasih!";
    }

    long unpaidTotal = 0;
    for (Order o : aktif) {
        if ("menunggu_pembayaran".equals(o.getStatus()) && o.getPrice() != null) unpaidTotal += o.getPrice();
    }
    if (latest == null) unpaidTotal = tagihanVal;

    Map<String, String> riwayatStatus = new LinkedHashMap<>();
    riwayatStatus.put("menunggu_pickup", "status-scheduled");
    riwayatStatus.put("menunggu_konfirmasi", "status-waiting");
    riwayatStatus.put("menunggu_pembayaran", "status-payment");
    riwayatStatus.put("diproses", "status-processing");
    riwayatStatus.put("diantar", "status-delivery");
    riwayatStatus.put("selesai", "status-complete");

    Map<String, String> detail = new LinkedHashMap<>();
    detail.put("Layanan", layanan);
    detail.put("Jenis", tipe);
    detail.put("Jadwal", jadwal);
    detail.put("Alamat", alamat);
    if (stepIndex >= 3) {
        detail.put("Berat", kg);
        detail.put("Tagihan", SwashConfig.formatRupiah(tagihanVal));
    }

    boolean isDelivering = "dalam_pengantaran".equals(stKey) || "diantar".equals(stKey);
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard | SWASH</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
    <link rel="stylesheet" href="<%= ctx %>/css/customer.css">
    <% if (isDelivering) { %>
        <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" crossorigin="">
    <% } %>
</head>
<body>
<div class="admin-layout">
    <%@ include file="_nav.jspf" %>

    <main class="admin-main">
        <header class="admin-topbar">
            <h1>Dashboard</h1>
            <div class="topbar-actions notif">
                <button type="button" class="icon-button" id="notif-toggle" aria-label="Notifikasi" aria-haspopup="true" aria-expanded="false" aria-controls="notif-panel">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.94 1.94 0 0 0 3.4 0"/></svg>
                    <span class="notif-count">1</span>
                </button>

                <div class="notif-panel" id="notif-panel" hidden>
                    <div class="notif-head">
                        <strong>Notifikasi</strong>
                        <button type="button" class="text-action" id="notif-read">Tandai dibaca</button>
                    </div>
                    <ul class="notif-list">
                        <li class="notif-item unread">
                            <span class="notif-icon notif-tagihan">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 4h16v16l-3-2-3 2-2-2-2 2-3-2-3 2z"/><path d="M8 9h8M8 13h5"/></svg>
                            </span>
                            <div>
                                <strong>Status pesanan terbaru</strong>
                                <p><%= esc(kode) %> · <%= esc(stLabel) %>.</p>
                                <small>Hari ini</small>
                            </div>
                        </li>
                    </ul>
                </div>
            </div>
        </header>

        <% if (flashSuccess != null) { %>
            <div class="flash" role="status"><%= esc(flashSuccess) %></div>
        <% } %>

        <section class="welcome-section">
            <h2>Halo, <%= esc(firstName) %>!</h2>
            <a href="<%= ctx %>/customer/pesanan/buat" class="primary-button">Buat Pesanan</a>
        </section>

        <section class="stats-grid">
            <article class="stat-card">
                <div class="stat-heading"><span>Pesanan Aktif</span></div>
                <strong class="stat-value"><%= aktif.size() %></strong>
            </article>
            <article class="stat-card">
                <div class="stat-heading"><span>Jadwal Terdekat</span></div>
                <strong class="stat-value stat-money"><%= esc(tanggal) %></strong>
                <p><%= esc(jam) %></p>
            </article>
            <article class="stat-card">
                <div class="stat-heading"><span>Perlu Dibayar</span></div>
                <strong class="stat-value stat-money"><%= SwashConfig.formatRupiah(unpaidTotal) %></strong>
            </article>
            <article class="stat-card">
                <div class="stat-heading"><span>Total Pesanan</span></div>
                <strong class="stat-value"><%= allOrders.size() %></strong>
            </article>
        </section>

        <section class="dashboard-grid">
            <article class="panel">
                <div class="panel-heading">
                    <div><h3>Lacak Pesananmu</h3></div>
                    <div class="trip-badges">
                        <span class="order-status <%= stClass %>"><%= stLabel %></span>
                    </div>
                </div>

                <div class="order-summary">
                    <div>
                        <strong><%= esc(kode) %></strong>
                        <span><%= esc(layanan) %> · <%= esc(tipe) %></span>
                    </div>
                    <div>
                        <span>Jadwal</span>
                        <strong><%= esc(jadwal) %></strong>
                    </div>
                </div>

                <ol class="tracker">
                    <% for (int i = 0; i < steps.length; i++) { %>
                        <li class="tracker-step <%= i < stepIndex ? "done" : (i == stepIndex ? "current" : "") %>">
                            <div class="tracker-dot"><%= i < stepIndex ? "✓" : (i + 1) %></div>
                            <strong><%= steps[i] %></strong>
                        </li>
                    <% } %>
                </ol>

                <p class="status-hint"><%= stHint %></p>

                <% if ("menunggu_pembayaran".equals(stKey)) { %>
                    <div class="bill-card">
                        <div class="bill-top">
                            <div><span>Berat cucian</span><strong><%= esc(kg) %></strong></div>
                            <div><span>Total tagihan</span><strong><%= SwashConfig.formatRupiah(tagihanVal) %></strong></div>
                        </div>
                        <a href="<%= ctx %>/customer/pembayaran" class="btn btn-primary">Bayar Sekarang</a>
                    </div>
                <% } %>

                <% if ("driver_menuju".equals(stKey) || isDelivering) { %>
                    <div class="driver-card">
                        <div class="driver-avatar">B</div>
                        <div class="driver-info">
                            <strong><%= (latest != null && latest.getJoinedDriverName() != null) ? esc(latest.getJoinedDriverName()) : "Bagas Pratama" %></strong>
                            <small>Driver SWASH</small>
                        </div>
                        <div class="driver-actions">
                            <a href="https://wa.me/6281234567800" target="_blank" rel="noopener" class="btn btn-ghost btn-sm">Chat</a>
                            <a href="tel:081234567800" class="btn btn-primary btn-sm">Telepon</a>
                        </div>
                    </div>
                <% } %>
            </article>

            <article class="panel">
                <div class="panel-heading"><div><h3>Detail Pesanan</h3></div></div>
                <div class="detail-list">
                    <% for (Map.Entry<String, String> entry : detail.entrySet()) { %>
                        <div class="detail-row"><span><%= entry.getKey() %></span><strong><%= esc(entry.getValue()) %></strong></div>
                    <% } %>
                </div>
            </article>
        </section>

        <% if (isDelivering) { %>
            <section class="panel">
                <div class="panel-heading"><div><h3>Posisi Driver</h3></div></div>
                <div id="map" class="map-box"></div>
            </section>
        <% } %>

        <section class="panel orders-panel">
            <div class="panel-heading orders-heading">
                <div><h3>Pesanan Berjalan</h3></div>
                <a href="<%= ctx %>/customer/pesanan" class="text-action">Semua Pesanan</a>
            </div>

            <% if (aktif.isEmpty()) { %>
                <p class="status-hint">Belum ada pesanan berjalan.</p>
            <% } else { %>
                <div class="table-responsive">
                    <table class="orders-table">
                        <thead>
                            <tr><th>ID Pesanan</th><th>Layanan</th><th>Jenis</th><th>Tanggal</th><th>Estimasi Tiba</th><th>Total</th><th>Status</th><th>Aksi</th></tr>
                        </thead>
                        <tbody>
                            <% for (Order o : aktif) { %>
                                <tr>
                                    <td class="order-id"><%= esc(o.getCode()) %></td>
                                    <td><%= esc(o.getServiceName()) %></td>
                                    <td><%= esc(o.getDeliveryLabel()) %></td>
                                    <td><%= esc(o.getPickupDate() != null ? o.getPickupDate() : (o.getCreatedAt() != null ? o.getCreatedAt().substring(0, Math.min(10, o.getCreatedAt().length())) : "-")) %></td>
                                    <td>
                                        <% if (o.getPaidAt() != null) { %>
                                            <%= esc(o.getPaidAt()) %>
                                        <% } else { %>
                                            <span class="eta-left">Setelah dibayar</span>
                                        <% } %>
                                    </td>
                                    <td><%= o.getPrice() != null ? SwashConfig.formatRupiah(o.getPrice()) : "Belum ditentukan" %></td>
                                    <td><span class="order-status <%= riwayatStatus.getOrDefault(o.getStatus(), "status-waiting") %>"><%= esc(o.getStatusLabel()) %></span></td>
                                    <td>
                                        <% if ("menunggu_pembayaran".equals(o.getStatus())) { %>
                                            <a href="<%= ctx %>/customer/pembayaran" class="btn btn-primary btn-sm">Bayar</a>
                                        <% } else { %>
                                            <a href="<%= ctx %>/customer/pesanan/detail?id=<%= o.getId() %>" class="text-action">Detail</a>
                                        <% } %>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </section>

        <footer class="admin-footer"><span>SWASH Laundry Service</span><span>Dashboard Pelanggan</span></footer>
    </main>
</div>

<script>
    (() => {
        const toggle = document.getElementById('notif-toggle');
        const panel = document.getElementById('notif-panel');
        const badge = toggle.querySelector('.notif-count');
        const setOpen = open => {
            panel.hidden = !open;
            toggle.setAttribute('aria-expanded', open);
        };
        toggle.addEventListener('click', e => { e.stopPropagation(); setOpen(panel.hidden); });
        panel.addEventListener('click', e => e.stopPropagation());
        document.addEventListener('click', () => setOpen(false));
        document.addEventListener('keydown', e => { if (e.key === 'Escape') setOpen(false); });
        document.getElementById('notif-read').addEventListener('click', () => {
            panel.querySelectorAll('.unread').forEach(el => el.classList.remove('unread'));
            if (badge) badge.hidden = true;
        });
    })();
</script>
<% if (isDelivering) { %>
    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" crossorigin=""></script>
    <script>
        const posisi = [-7.2900, 112.7340];
        const peta = L.map('map').setView(posisi, 15);
        L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
            maxZoom: 19,
            attribution: '&copy; OpenStreetMap'
        }).addTo(peta);
        L.marker(posisi).addTo(peta).bindPopup('Driver sedang menuju lokasimu').openPopup();
    </script>
<% } %>
</body>
</html>
