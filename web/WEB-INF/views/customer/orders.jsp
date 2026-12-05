<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.LinkedHashMap, java.util.List, java.util.Map, swash.config.SwashConfig, swash.pesanan.Order" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    private String fmtKg(Double w) {
        if (w == null) return "-";
        String s = String.format(new java.util.Locale("id", "ID"), "%.2f", w);
        s = s.replaceAll("0+$", "").replaceAll(",$", "");
        return s + " kg";
    }
%>
<%
    String ctx = request.getContextPath();
    List<Order> orders = (List<Order>) request.getAttribute("orders");
    String flashSuccess = (String) session.getAttribute("flashSuccess");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");

    Map<String, String> kelasStatus = new LinkedHashMap<>();
    kelasStatus.put("menunggu_pickup", "status-scheduled");
    kelasStatus.put("menunggu_konfirmasi", "status-waiting");
    kelasStatus.put("menunggu_pembayaran", "status-payment");
    kelasStatus.put("diproses", "status-processing");
    kelasStatus.put("diantar", "status-delivery");
    kelasStatus.put("selesai", "status-complete");
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pesanan Saya | SWASH</title>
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
            <h1>Pesanan Saya</h1>
        </header>

        <% if (flashSuccess != null) { %>
            <div class="flash" role="status"><%= esc(flashSuccess) %></div>
        <% } %>

        <section class="panel">
            <% if (orders == null || orders.isEmpty()) { %>
                <p>Belum ada pesanan.</p>
                <a href="<%= ctx %>/customer/pesanan/buat" class="btn btn-primary">Buat pesanan pertama</a>
            <% } else { %>
                <div class="table-responsive">
                    <table class="orders-table">
                        <thead>
                            <tr><th>Kode</th><th>Layanan</th><th>Jasa</th><th>Berat</th><th>Total</th><th>Estimasi Tiba</th><th>Status</th><th>Aksi</th></tr>
                        </thead>
                        <tbody>
                            <% for (Order order : orders) {
                                   boolean selesai = "selesai".equals(order.getStatus());
                                   String created = order.getCreatedAt() != null ? order.getCreatedAt().substring(0, Math.min(10, order.getCreatedAt().length())) : "-";
                            %>
                                <tr>
                                    <td class="order-id"><%= esc(order.getCode()) %><br><small><%= esc(created) %></small></td>
                                    <td><%= esc(order.getServiceName()) %></td>
                                    <td><%= esc(order.getDeliveryLabel()) %></td>
                                    <td><%= fmtKg(order.getWeight()) %></td>
                                    <td><%= order.getPrice() != null ? SwashConfig.formatRupiah(order.getPrice()) : "-" %></td>
                                    <td>
                                        <% if (order.getPaidAt() != null) { %>
                                            <%= esc(order.getPaidAt()) %>
                                        <% } else if (selesai) { %>
                                            -
                                        <% } else { %>
                                            <small class="eta-left">Setelah dibayar</small>
                                        <% } %>
                                    </td>
                                    <td>
                                        <span class="order-status <%= kelasStatus.getOrDefault(order.getStatus(), "status-waiting") %>"><%= esc(order.getStatusLabel()) %></span>
                                    </td>
                                    <td><a href="<%= ctx %>/customer/pesanan/detail?id=<%= order.getId() %>" class="text-action">Detail</a></td>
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
</body>
</html>
