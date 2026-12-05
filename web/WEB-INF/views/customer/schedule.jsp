<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true" %>
<%@ page import="java.util.ArrayList, java.util.LinkedHashMap, java.util.List, java.util.Map, swash.config.SwashConfig, swash.pesanan.Order" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    List<Order> allOrders = (List<Order>) request.getAttribute("orders");
    List<Order> activeOrders = new ArrayList<>();
    if (allOrders != null) {
        for (Order o : allOrders) {
            if (!"selesai".equals(o.getStatus()) && !"ditolak".equals(o.getStatus())) {
                activeOrders.add(o);
            }
        }
    }

    Map<String, String> flowFull = new LinkedHashMap<>();
    flowFull.put("menunggu_pickup", "Menunggu dijemput");
    flowFull.put("menunggu_konfirmasi", "Ditimbang, menunggu konfirmasi admin");
    flowFull.put("menunggu_pembayaran", "Menunggu pembayaran");
    flowFull.put("diproses", "Sedang dicuci");
    flowFull.put("diantar", "Sedang diantar");
    flowFull.put("selesai", "Selesai");

    Map<String, String> statusClass = new LinkedHashMap<>();
    statusClass.put("menunggu_pickup", "status-waiting");
    statusClass.put("menunggu_konfirmasi", "status-waiting");
    statusClass.put("menunggu_pembayaran", "status-payment");
    statusClass.put("diproses", "status-processing");
    statusClass.put("diantar", "status-delivery");
    statusClass.put("selesai", "status-complete");

    List<String> keys = new ArrayList<>(flowFull.keySet());
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Antar Jemput | SWASH</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
    <link rel="stylesheet" href="<%= ctx %>/css/customer.css">
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css">
</head>
<body>
<div class="admin-layout">
    <%@ include file="_nav.jspf" %>

    <main class="admin-main">
        <header class="admin-topbar">
            <h1>Antar Jemput</h1>
        </header>

        <% if (activeOrders.isEmpty()) { %>
            <section class="panel">
                <p>Belum ada pesanan yang sedang berjalan.</p>
                <a href="<%= ctx %>/customer/pesanan/buat" class="btn btn-primary">Buat pesanan</a>
            </section>
        <% } else { %>
            <% for (Order order : activeOrders) {
                   int curIdx = keys.indexOf(order.getStatus());
                   boolean isDelivering = "diantar".equals(order.getStatus());
                   boolean hasDriver = order.getDriverId() != null || order.getJoinedDriverName() != null;
                   boolean showDriver = hasDriver && ("menunggu_pickup".equals(order.getStatus()) || isDelivering);
                   String driverName = order.getJoinedDriverName() != null ? order.getJoinedDriverName() : "Driver SWASH";
                   String driverInitial = driverName.substring(0, 1).toUpperCase();
                   double destLat = order.getLat() != null ? order.getLat() : -7.3126;
                   double destLng = order.getLng() != null ? order.getLng() : 112.7283;
            %>
                <section class="panel trip-card">
                    <div class="trip-head">
                        <div class="order-id"><%= esc(order.getCode()) %><br><small><%= esc(order.getServiceName()) %></small></div>
                        <div class="trip-badges">
                            <span class="order-status <%= statusClass.getOrDefault(order.getStatus(), "") %>"><%= esc(flowFull.getOrDefault(order.getStatus(), order.getStatusLabel())) %></span>
                        </div>
                    </div>

                    <div class="stepper" aria-label="Progres pesanan">
                        <% for (int i = 0; i < keys.size(); i++) { %>
                            <span class="<%= (curIdx >= 0 && i <= curIdx) ? "done" : "" %>" title="<%= flowFull.get(keys.get(i)) %>"></span>
                        <% } %>
                    </div>

                    <% if (order.getPaidAt() != null && !order.getPaidAt().trim().isEmpty()) { %>
                        <div class="eta-box">
                            <span>Estimasi diantar</span>
                            <strong>1 hari setelah pembayaran (<%= esc(order.getPaidAt()) %>)</strong>
                        </div>
                    <% } else { %>
                        <p class="eta-note">Diantar 1 hari setelah pembayaran.</p>
                    <% } %>

                    <% if ("antar_jemput".equals(order.getDeliveryType()) && "menunggu_pickup".equals(order.getStatus())) { %>
                        <p>Jemput: <%= esc(order.getPickupDate() != null ? order.getPickupDate() : "-") %>, <%= esc(order.getPickupTime() != null ? order.getPickupTime() : "-") %> WIB<br>
                           <small><%= esc(order.getAddress()) %></small></p>
                    <% } %>

                    <% if ("menunggu_konfirmasi".equals(order.getStatus())) { %>
                        <div class="notice">Pesananmu sudah ditimbang. Admin sedang menghitung tagihan.</div>
                    <% } %>

                    <% if ("menunggu_pembayaran".equals(order.getStatus())) { %>
                        <div class="notice">
                            Berat <%= order.getWeight() != null ? order.getWeight() : 0 %> kg, total <%= order.getPrice() != null ? SwashConfig.formatRupiah(order.getPrice()) : "-" %>.
                            <a href="<%= ctx %>/customer/pembayaran" class="btn btn-primary btn-sm">Bayar sekarang</a>
                        </div>
                    <% } %>

                    <% if (showDriver) { %>
                        <div class="notice alert" id="arrived-<%= order.getId() %>" hidden>
                            <%= isDelivering ? "Driver sudah di depan. Silakan keluar untuk menerima laundry." : "Driver sudah di depan. Silakan serahkan laundry." %>
                        </div>

                        <p class="trip-eta"><span class="live-dot"></span><span id="eta-<%= order.getId() %>"></span></p>
                        <div class="map-box"
                             id="map-<%= order.getId() %>"
                             data-order="<%= order.getId() %>"
                             data-status="<%= esc(order.getStatus()) %>"
                             data-driver-lat="-7.2975" data-driver-lng="112.7390"
                             data-dest-lat="<%= destLat %>" data-dest-lng="<%= destLng %>"
                             data-dest-label="<%= isDelivering ? "Alamatmu" : "Lokasi jemput" %>"></div>

                        <div class="driver-card">
                            <div class="driver-avatar"><%= driverInitial %></div>
                            <div class="driver-info"><strong><%= esc(driverName) %></strong><br><small>Driver SWASH &middot; ditugaskan admin</small></div>
                            <div class="driver-actions">
                                <a href="https://wa.me/6281234567800" target="_blank" rel="noopener" class="btn btn-ghost btn-sm">Chat</a>
                                <a href="tel:081234567800" class="btn btn-primary btn-sm">Telepon</a>
                            </div>
                        </div>

                        <dialog class="report-dialog" id="report-<%= order.getId() %>">
                            <form method="POST" action="#" class="report-form" data-report="<%= order.getId() %>">
                                <h3>Laporkan driver</h3>
                                <select name="category" required>
                                    <option value="">Pilih masalah</option>
                                    <option>Driver tidak sopan</option>
                                    <option>Driver tidak datang atau terlalu lama</option>
                                    <option>Laundry rusak atau hilang</option>
                                    <option>Minta bayaran di luar tagihan</option>
                                    <option>Lainnya</option>
                                </select>
                                <textarea name="description" rows="4" required maxlength="1000" placeholder="Ceritakan kejadiannya"></textarea>
                                <div class="driver-actions">
                                    <button type="button" class="btn btn-ghost btn-sm" data-close>Batal</button>
                                    <button class="btn btn-primary">Kirim laporan</button>
                                </div>
                            </form>
                        </dialog>
                    <% } %>

                    <p class="notice" id="report-note-<%= order.getId() %>" hidden></p>

                    <div class="trip-links">
                        <a href="<%= ctx %>/customer/pesanan/detail?id=<%= order.getId() %>" class="text-action">Detail pesanan</a>
                        <% if (showDriver) { %>
                            <button type="button" class="text-action text-danger" id="report-btn-<%= order.getId() %>" data-open="report-<%= order.getId() %>">Laporkan driver</button>
                        <% } %>
                    </div>
                </section>
            <% } %>
        <% } %>

        <div class="swash-toast" id="toast" hidden></div>
        <footer class="admin-footer"><span>SWASH Laundry Service</span><span>Dashboard Pelanggan</span></footer>
    </main>
</div>

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
    function toast(text) {
        const t = document.getElementById('toast');
        t.textContent = text;
        t.hidden = false;
        clearTimeout(t._timer);
        t._timer = setTimeout(() => t.hidden = true, 2500);
    }

    function jarakKm(a, b) {
        const r = Math.PI / 180;
        const dLat = (b[0] - a[0]) * r, dLng = (b[1] - a[1]) * r;
        const x = Math.sin(dLat / 2) ** 2 + Math.cos(a[0] * r) * Math.cos(b[0] * r) * Math.sin(dLng / 2) ** 2;
        return 6371 * 2 * Math.asin(Math.sqrt(x));
    }

    function formatDurasi(menit) {
        const j = Math.floor(menit / 60), m = menit % 60;
        if (j === 0) return `${menit} menit`;
        return m ? `${j} jam ${m} menit` : `${j} jam`;
    }

    document.querySelectorAll('.map-box[data-order]').forEach(el => {
        const driverPos = [+el.dataset.driverLat, +el.dataset.driverLng];
        const destPos = [+el.dataset.destLat, +el.dataset.destLng];
        const eta = document.getElementById('eta-' + el.dataset.order);

        const map = L.map(el).fitBounds([driverPos, destPos], { padding: [40, 40] });
        L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', { attribution: '&copy; OpenStreetMap' }).addTo(map);
        const pin = kelas => L.divIcon({ className: '', html: `<span class="map-pin ${kelas}"></span>`, iconSize: [22, 22], iconAnchor: [11, 11] });
        const label = { permanent: true, direction: 'top', offset: [0, -10] };
        L.marker(destPos, { icon: pin('map-pin-dest') }).addTo(map).bindTooltip(el.dataset.destLabel, label);
        L.marker(driverPos, { icon: pin('map-pin-driver') }).addTo(map).bindTooltip('Driver', label);

        const km = jarakKm(driverPos, destPos);
        const menit = Math.max(1, Math.round(km / 25 * 60));
        eta.textContent = km < 0.05 ? 'Driver sudah sampai' : `Sekitar ${km.toFixed(1)} km lagi, \u00b1 ${formatDurasi(menit)}`;
    });

    document.querySelectorAll('[data-open]').forEach(b =>
        b.addEventListener('click', () => document.getElementById(b.dataset.open).showModal()));
    document.querySelectorAll('dialog [data-close]').forEach(b =>
        b.addEventListener('click', () => b.closest('dialog').close()));

    document.querySelectorAll('form[data-report]').forEach(f => {
        f.addEventListener('submit', e => {
            e.preventDefault();
            const id = f.dataset.report;
            const note = document.getElementById('report-note-' + id);
            note.textContent = 'Laporanmu sudah terkirim dan menunggu ditinjau admin.';
            note.hidden = false;
            document.getElementById('report-btn-' + id).hidden = true;
            f.closest('dialog').close();
            f.reset();
            toast('Laporan terkirim ke admin');
        });
    });
</script>
</body>
</html>
