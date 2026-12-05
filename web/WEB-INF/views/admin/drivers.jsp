<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.ArrayList, java.util.HashSet, java.util.List, java.util.Set, swash.pesanan.Order, swash.profil.User" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    private String initials(String name) {
        if (name == null || name.trim().isEmpty()) return "D";
        String[] parts = name.trim().split("\\s+");
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < Math.min(2, parts.length); i++) {
            sb.append(parts[i].substring(0, 1).toUpperCase());
        }
        return sb.toString();
    }
%>
<%
    String ctx = request.getContextPath();
    List<User> drivers = (List<User>) request.getAttribute("drivers");
    List<Order> orders = (List<Order>) request.getAttribute("orders");
    if (drivers == null) drivers = new ArrayList<>();
    if (orders == null) orders = new ArrayList<>();

    String flashSuccess = (String) session.getAttribute("flashSuccess");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");

    Set<Integer> busyDriverIds = new HashSet<>();
    List<Order> assignOrders = new ArrayList<>();
    List<Order> driverTasks = new ArrayList<>();
    for (Order o : orders) {
        if (o.getDriverId() != null) {
            driverTasks.add(o);
            if (!"selesai".equals(o.getStatus())) busyDriverIds.add(o.getDriverId());
        } else if ("menunggu_pickup".equals(o.getStatus()) && "antar_jemput".equals(o.getDeliveryType())) {
            assignOrders.add(o);
        }
    }

    int onlineCount = drivers.size();
    int busyCount = busyDriverIds.size();
    int freeCount = Math.max(0, onlineCount - busyCount);
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Monitoring Driver | SWASH Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.css">
</head>
<body>
<div class="admin-layout">
    <%@ include file="_nav.jspf" %>

    <main class="admin-main">
        <header class="admin-topbar">
            <div><span class="topbar-label">SWASH / ADMIN</span><h1>Monitoring Driver</h1></div>

            <div class="topbar-actions">
                <%@ include file="_notifications.jspf" %>
            </div>
        </header>

        <section class="welcome-section">
            <div>
                <p class="welcome-label">OPERASIONAL</p>
                <h2>Pantau dan tugaskan driver</h2>
                <p>Driver yang online muncul otomatis di sini. Pilih driver untuk tiap pesanan, lalu tunggu konfirmasi dari driver.</p>
            </div>
        </section>

        <section class="stats-grid">
            <article class="stat-card"><div class="stat-heading"><span>Driver Online</span></div><strong class="stat-value"><%= onlineCount %></strong><p>Dari <%= drivers.size() %> driver terdaftar</p></article>
            <article class="stat-card"><div class="stat-heading"><span>Sedang Bertugas</span></div><strong class="stat-value"><%= busyCount %></strong><p>Pickup atau pengantaran berjalan</p></article>
            <article class="stat-card"><div class="stat-heading"><span>Tersedia</span></div><strong class="stat-value"><%= freeCount %></strong><p>Siap menerima tugas baru</p></article>
            <article class="stat-card"><div class="stat-heading"><span>Menunggu Driver</span></div><strong class="stat-value"><%= assignOrders.size() %></strong><p>Pesanan belum punya driver</p></article>
        </section>

        <section class="drv-grid">
            <article class="panel">
                <div class="panel-heading"><div><span class="panel-eyebrow">AREA OPERASIONAL</span><h3>Peta Lokasi Driver</h3></div></div>
                <div id="adminLiveMap" class="drv-map" data-url="<%= ctx %>/admin/driver/locations"></div>
                <p class="demo-note" id="adminLiveNote">Menunggu driver membagikan lokasi...</p>
            </article>

            <article class="panel">
                <div class="panel-heading"><div><span class="panel-eyebrow">DAFTAR DRIVER</span><h3>Status Driver</h3></div><span class="driver-count"><%= onlineCount %> online</span></div>
                <div class="drv-list">
                    <% for (User d : drivers) {
                           boolean busy = busyDriverIds.contains(d.getId());
                           String code = (d.getCode() != null && !d.getCode().trim().isEmpty()) ? d.getCode() : String.format("DR-%03d", d.getId());
                           String vehicle = (d.getVehicle() != null && !d.getVehicle().trim().isEmpty()) ? d.getVehicle() : "Motor";
                    %>
                        <div class="drv-item">
                            <div class="drv-avatar"><%= initials(d.getName()) %></div>
                            <div class="drv-info">
                                <strong><%= esc(d.getName()) %></strong>
                                <small><%= esc(code) %> &middot; <%= esc(vehicle) %> &middot; <%= busy ? "Sedang bertugas" : "Siap menerima tugas" %></small>
                            </div>
                            <div class="drv-side">
                                <span class="st-chip <%= busy ? "st-busy" : "st-free" %>"><%= busy ? "Bertugas" : "Tersedia" %></span>
                            </div>
                        </div>
                    <% } %>
                </div>
            </article>
        </section>

        <section class="panel">
            <div class="panel-heading">
                <div><span class="panel-eyebrow">PENUGASAN</span><h3>Tugaskan driver ke pesanan</h3></div>
                <span class="driver-count"><%= assignOrders.size() %> menunggu driver</span>
            </div>

            <% if (flashSuccess != null) { %>
                <div class="flash"><%= esc(flashSuccess) %></div>
            <% } %>

            <% if (assignOrders.isEmpty()) { %>
                <p class="demo-note">Semua pesanan sudah punya driver.</p>
            <% } else {
                   for (Order o : assignOrders) { %>
                <form method="POST" action="<%= ctx %>/admin/pesanan/driver" class="assign-card">
                    <input type="hidden" name="order_id" value="<%= o.getId() %>">
                    <input type="hidden" name="back" value="driver">
                    <div class="assign-info">
                        <strong><%= esc(o.getCode()) %> &middot; <%= esc(o.getCustomerLabel()) %></strong>
                        <small>Jemput <%= esc(o.getPickupTime() != null ? o.getPickupTime() : "") %> &middot; <%= esc(o.getAddress()) %></small>
                    </div>
                    <select name="driver_id" class="assign-select" required aria-label="Pilih driver untuk <%= esc(o.getCode()) %>">
                        <option value="" disabled selected>Pilih driver online</option>
                        <% for (User d : drivers) { %>
                            <option value="<%= d.getId() %>"><%= esc(d.getName()) %> (<%= busyDriverIds.contains(d.getId()) ? "sedang bertugas" : "tersedia" %>)</option>
                        <% } %>
                    </select>
                    <button class="assign-btn">Tugaskan</button>
                </form>
            <%     }
               } %>
        </section>

        <section class="panel orders-panel panel-space-top">
            <div class="panel-heading orders-heading">
                <div><span class="panel-eyebrow">TUGAS DRIVER</span><h3>Daftar Pickup dan Pengantaran</h3></div>
                <input type="search" class="drv-search" placeholder="Cari driver atau pesanan" aria-label="Cari tugas driver" oninput="filterDriverTasks(this.value)">
            </div>
            <div class="table-responsive">
                <table class="orders-table">
                    <thead><tr><th>Driver</th><th>ID Pesanan</th><th>Jenis Tugas</th><th>Tujuan</th><th>Jadwal</th><th>Status</th></tr></thead>
                    <tbody id="driverTaskRows">
                        <% if (driverTasks.isEmpty()) { %>
                            <tr><td colspan="6">Belum ada tugas driver.</td></tr>
                        <% } else {
                               for (Order t : driverTasks) {
                                   String dName = t.getJoinedDriverName() != null ? t.getJoinedDriverName() : "Driver";
                                   String stCls = "selesai".equals(t.getStatus()) ? "status-complete" : ("diantar".equals(t.getStatus()) ? "status-payment" : "status-processing");
                        %>
                            <tr>
                                <td><div class="customer-cell"><span class="customer-avatar"><%= initials(dName) %></span><span><%= esc(dName) %></span></div></td>
                                <td class="order-id"><%= esc(t.getCode()) %></td>
                                <td><%= "diantar".equals(t.getStatus()) ? "Pengantaran" : "Pickup" %></td>
                                <td><%= esc(t.getAddress()) %></td>
                                <td><%= esc(t.getPickupTime() != null ? t.getPickupTime() : "\u2014") %></td>
                                <td><span class="order-status <%= stCls %>"><%= esc(t.getStatusLabel()) %></span></td>
                            </tr>
                        <%     }
                           } %>
                    </tbody>
                </table>
            </div>
        </section>

        <footer class="admin-footer"><span>SWASH Laundry Service</span><span>Panel Administrasi</span></footer>
    </main>
</div>

<script>
function filterDriverTasks(query) {
    document.querySelectorAll('#driverTaskRows tr').forEach(function (row) {
        row.style.display = row.innerText.toLowerCase().includes(query.toLowerCase()) ? '' : 'none';
    });
}
</script>
<script src="https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
(function () {
    var el = document.getElementById('adminLiveMap');
    var note = document.getElementById('adminLiveNote');
    var map = L.map(el).setView([-7.29, 112.734], 12);
    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', { maxZoom: 19, attribution: '&copy; OpenStreetMap' }).addTo(map);
    var markers = {}, fitted = false;

    function refresh() {
        fetch(el.dataset.url, { headers: { 'Accept': 'application/json' }, credentials: 'same-origin' })
            .then(function (r) { return r.json(); })
            .then(function (list) {
                Object.keys(markers).forEach(function (k) {
                    if (!list.some(function (d) { return d.code === k; })) { map.removeLayer(markers[k]); delete markers[k]; }
                });
                list.forEach(function (d) {
                    var ll = [d.lat, d.lng];
                    if (markers[d.code]) { markers[d.code].setLatLng(ll); }
                    else { markers[d.code] = L.marker(ll).addTo(map).bindPopup(d.name + ' (' + d.code + ')'); }
                });
                if (list.length && !fitted) { map.setView([list[0].lat, list[0].lng], 15); fitted = true; }
                note.textContent = list.length
                    ? list.length + ' driver membagikan lokasi. Diperbarui ' + new Date().toLocaleTimeString('id-ID') + '.'
                    : 'Belum ada driver yang membagikan lokasi.';
            })
            .catch(function () { note.textContent = 'Gagal memuat lokasi driver.'; });
    }
    refresh();
    setInterval(refresh, 5000);
})();
</script>
</body>
</html>
