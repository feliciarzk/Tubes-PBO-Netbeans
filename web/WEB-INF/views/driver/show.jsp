<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="swash.config.SwashConfig, swash.pesanan.Order" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    Order task = (Order) request.getAttribute("task");
    String tType = "diantar".equals(task.getStatus()) ? "antar" : "jemput";
    boolean pending = "menunggu_konfirmasi".equals(task.getStatus());
    int pricePerKg = SwashConfig.getServicePrice(task.getService());
    double weightVal = task.getWeight() != null ? task.getWeight() : 0.0;
    long total = Math.round(weightVal * pricePerKg);
    String phone = task.getEffectiveCustomerPhone();
    String waPhone = phone.replaceAll("\\D", "").replaceFirst("^0+", "");
    double lat = task.getLat() != null ? task.getLat() : SwashConfig.OUTLET_LAT;
    double lng = task.getLng() != null ? task.getLng() : SwashConfig.OUTLET_LNG;
    String time = (task.getPickupTime() != null && !task.getPickupTime().trim().isEmpty()) ? task.getPickupTime() : "09.00 - 11.00";
    String flashSuccess = (String) session.getAttribute("flashSuccess");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="driver-location-url" content="<%= ctx %>/driver/lokasi">
    <title><%= esc(task.getCode()) %> | SWASH</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/driver.css">
</head>
<body>
    <%@ include file="_header.jspf" %>

    <main class="driver-wrap">
        <% if (flashSuccess != null) { %>
            <div class="flash"><%= esc(flashSuccess) %></div>
        <% } %>

        <a href="<%= ctx %>/driver/dashboard" class="back-link"><i class="bi bi-arrow-left"></i> Semua tugas</a>

        <article class="task-card" style="margin-top:12px;">
            <div class="task-top">
                <span class="time-pill"><%= esc(time) %></span>
                <span class="chip chip-<%= tType %>"><%= "jemput".equals(tType) ? "Jemput" : "Antar" %></span>
            </div>
            <h1 class="task-name"><%= esc(task.getCustomerLabel()) %></h1>
            <div class="task-meta"><%= esc(task.getCode()) %> &middot; <%= esc(task.getServiceName()) %></div>
            <div class="task-meta"><i class="bi bi-geo-alt"></i><%= esc(task.getAddress()) %></div>

            <div class="action-grid">
                <a href="tel:<%= esc(phone) %>" class="btn btn-ghost"><i class="bi bi-telephone"></i>Telepon</a>
                <a href="https://wa.me/62<%= waPhone %>" target="_blank" rel="noopener" class="btn btn-wa"><i class="bi bi-whatsapp"></i>Chat</a>
                <a href="<%= ctx %>/driver/peta?task=<%= task.getId() %>" class="btn btn-ghost"><i class="bi bi-map"></i>Lihat di peta</a>
                <a href="https://www.google.com/maps/dir/?api=1&destination=<%= lat %>,<%= lng %>" target="_blank" rel="noopener" class="btn btn-primary"><i class="bi bi-signpost-2"></i>Rute</a>
            </div>
        </article>

        <% if ("jemput".equals(tType)) { %>
            <article class="task-card <%= pending ? "pending-card" : "" %>">
                <% if (pending) { %>
                    <h2 class="card-title"><i class="bi bi-hourglass-split"></i> Menunggu verifikasi admin</h2>
                    <div class="info-row"><span>Berat diajukan</span><strong><%= task.getWeight() != null ? task.getWeight() : 0 %> kg</strong></div>
                    <div class="info-row"><span>Tarif</span><strong><%= SwashConfig.formatRupiah(pricePerKg) %> / kg</strong></div>
                    <div class="info-row"><span>Total</span><strong><%= SwashConfig.formatRupiah(total) %></strong></div>
                    <p class="note">Salah timbang? Ubah beratnya di bawah selama admin belum memverifikasi. Tagihan baru dikirim ke customer setelah admin memverifikasi. Kalau admin menolak, kamu diminta menimbang ulang.</p>
                <% } else { %>
                    <h2 class="card-title">Timbang cucian</h2>
                <% } %>

                <form method="POST" action="<%= ctx %>/driver/tugas/berat">
                    <input type="hidden" name="order_id" value="<%= task.getId() %>">
                    <label for="weight" class="field-label"><%= pending ? "Ubah berat (kg)" : "Berat (kg)" %></label>
                    <input type="number" step="0.1" min="0.1" inputmode="decimal" name="weight" id="weight"
                           class="input" placeholder="0.0" value="<%= task.getWeight() != null ? task.getWeight() : "" %>" required>

                    <div class="total-box">
                        <div>
                            <small>Tarif <%= esc(task.getServiceName()) %></small>
                            <span><%= SwashConfig.formatRupiah(pricePerKg) %> / kg</span>
                        </div>
                        <div>
                            <small style="text-align:right">Total</small>
                            <div class="total-value" id="total">Rp0</div>
                        </div>
                    </div>

                    <button class="btn btn-primary">
                        <i class="bi bi-send"></i><%= pending ? "Perbarui berat" : "Ajukan ke customer" %>
                    </button>

                    <% if (!pending) { %>
                        <p class="note">Admin memeriksa dulu sebelum tagihan dikirim ke customer.</p>
                    <% } %>
                </form>
            </article>
        <% } %>

        <article class="task-card">
            <h2 class="card-title">Update status</h2>
            <form method="POST" action="<%= ctx %>/driver/tugas/status" class="stack">
                <input type="hidden" name="order_id" value="<%= task.getId() %>">
                <% if ("jemput".equals(tType)) { %>
                    <button name="status" value="dalam_perjalanan" class="btn btn-ghost">Berangkat ke lokasi</button>
                    <button name="status" value="dijemput" class="btn btn-primary" <%= task.getWeight() == null ? "disabled" : "" %>>Cucian sudah dijemput</button>
                    <% if (task.getWeight() == null) { %>
                        <p class="note" style="margin-top:0">Timbang dan ajukan berat dulu sebelum menandai sudah dijemput.</p>
                    <% } %>
                <% } else { %>
                    <button name="status" value="sedang_diantar" class="btn btn-ghost">Berangkat mengantar</button>
                    <button name="status" value="selesai" class="btn btn-primary">Cucian sudah diterima customer</button>
                <% } %>
            </form>
        </article>
    </main>

    <%@ include file="_bottom.jspf" %>
    <script>
        (function () {
            var pricePerKg = <%= pricePerKg %>;
            var input = document.getElementById('weight');
            var total = document.getElementById('total');
            if (!input || !total) return;
            function render() {
                var kg = parseFloat(input.value) || 0;
                total.textContent = 'Rp' + Math.round(kg * pricePerKg).toLocaleString('id-ID');
            }
            input.addEventListener('input', render);
            render();
        })();
    </script>
</body>
</html>
