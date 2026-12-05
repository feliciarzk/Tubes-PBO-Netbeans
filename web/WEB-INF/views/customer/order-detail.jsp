<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.LinkedHashMap, java.util.Map, swash.config.SwashConfig, swash.pesanan.Order" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    private String fmtKg(Double w) {
        if (w == null) return "Belum ditimbang";
        String s = String.format(new java.util.Locale("id", "ID"), "%.2f", w);
        s = s.replaceAll("0+$", "").replaceAll(",$", "");
        return s + " kg";
    }
%>
<%
    String ctx = request.getContextPath();
    Order order = (Order) request.getAttribute("order");
    String[] steps = {
        "Pesanan dibuat",
        "antar_jemput".equals(order.getDeliveryType()) ? "Dijemput & ditimbang" : "Diterima & ditimbang",
        "Menunggu pembayaran",
        "Diproses",
        "Diantar",
        "Selesai"
    };
    int current = "selesai".equals(order.getStatus()) ? steps.length : order.getStatusStep();
    int hargaPerKg = SwashConfig.getServicePrice(order.getService());

    Map<String, String> detail = new LinkedHashMap<>();
    detail.put("Layanan", order.getServiceName());
    detail.put("Jasa", order.getDeliveryLabel());
    if (order.getPickupDate() != null && !order.getPickupDate().trim().isEmpty()) {
        detail.put("Pickup", order.getPickupDate() + (order.getPickupTime() != null ? ", " + order.getPickupTime() + " WIB" : ""));
    }
    detail.put("Alamat", order.getAddress() != null ? order.getAddress() : "-");
    detail.put("Berat", fmtKg(order.getWeight()));
    detail.put("Total", order.getPrice() != null ? SwashConfig.formatRupiah(order.getPrice()) : "Belum ditentukan");
    if (order.getPaidAt() != null && !order.getPaidAt().trim().isEmpty()) {
        detail.put("Dibayar", order.getPaidAt() + " (" + order.getPaymentMethodLabel() + ")");
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= esc(order.getCode()) %> | SWASH</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
    <link rel="stylesheet" href="<%= ctx %>/css/customer.css">
</head>
<body>
<div class="admin-layout">
    <%@ include file="_nav.jspf" %>

    <main class="admin-main">
        <header class="admin-topbar">
            <h1>Pesanan <%= esc(order.getCode()) %></h1>
            <div class="topbar-actions">
                <a href="<%= ctx %>/customer/pesanan" class="btn btn-ghost">Kembali</a>
            </div>
        </header>

        <section class="panel">
            <div class="panel-heading">
                <h3>Status</h3>
            </div>
            <ol class="tracker">
                <% for (int i = 0; i < steps.length; i++) { %>
                    <li class="tracker-step <%= i < current ? "done" : (i == current ? "current" : "") %>">
                        <div class="tracker-dot"><%= i < current ? "✓" : (i + 1) %></div>
                        <strong><%= steps[i] %></strong>
                    </li>
                <% } %>
            </ol>

            <% if (order.getPaidAt() != null && !order.getPaidAt().trim().isEmpty()) { %>
                <div class="eta-box">
                    <span><%= "selesai".equals(order.getStatus()) ? "Target tiba" : "Estimasi tiba" %></span>
                    <strong>1 hari setelah pembayaran (<%= esc(order.getPaidAt()) %>)</strong>
                </div>
            <% } else if (!"menunggu_pickup".equals(order.getStatus())) { %>
                <p class="status-hint">Diantar 1 hari setelah pembayaran.</p>
            <% } %>
        </section>

        <% if ("menunggu_pembayaran".equals(order.getStatus())) { %>
            <section class="panel">
                <div class="bill-card">
                    <div class="bill-top">
                        <div><span>Berat &times; harga per kg</span><strong><%= fmtKg(order.getWeight()) %> &times; <%= SwashConfig.formatRupiah(hargaPerKg) %></strong></div>
                        <div><span>Total tagihan</span><strong><%= order.getPrice() != null ? SwashConfig.formatRupiah(order.getPrice()) : "-" %></strong></div>
                    </div>
                    <a href="<%= ctx %>/customer/pembayaran" class="btn btn-primary">Bayar Sekarang</a>
                </div>
            </section>
        <% } else if ("menunggu_konfirmasi".equals(order.getStatus())) { %>
            <section class="panel">
                <p class="status-hint">Menunggu penimbangan dan konfirmasi admin.</p>
            </section>
        <% } %>

        <section class="panel">
            <div class="panel-heading"><h3>Detail Pesanan</h3></div>
            <div class="detail-list">
                <% for (Map.Entry<String, String> entry : detail.entrySet()) { %>
                    <div class="detail-row"><span><%= entry.getKey() %></span><strong><%= esc(entry.getValue()) %></strong></div>
                <% } %>
            </div>
        </section>

        <footer class="admin-footer"><span>SWASH Laundry Service</span><span>Dashboard Pelanggan</span></footer>
    </main>
</div>
</body>
</html>
