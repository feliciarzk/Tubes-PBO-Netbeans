<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.ArrayList, java.util.List, swash.config.SwashConfig, swash.pesanan.Order" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    private String taskType(Order o) {
        return "diantar".equals(o.getStatus()) ? "antar" : "jemput";
    }
    private String taskTime(Order o) {
        return (o.getPickupTime() != null && !o.getPickupTime().trim().isEmpty()) ? o.getPickupTime() : "09.00 - 11.00";
    }
%>
<%
    String ctx = request.getContextPath();
    List<Order> allTasks = (List<Order>) request.getAttribute("tasks");
    List<Order> active = new ArrayList<>();
    int jemputCount = 0;
    int antarCount = 0;
    int doneToday = 0;
    if (allTasks != null) {
        for (Order o : allTasks) {
            if ("selesai".equals(o.getStatus())) {
                doneToday++;
            } else if ("menunggu_pickup".equals(o.getStatus()) || "menunggu_konfirmasi".equals(o.getStatus()) || "diantar".equals(o.getStatus())) {
                active.add(o);
                if ("diantar".equals(o.getStatus())) antarCount++; else jemputCount++;
            }
        }
    }
    Order next = active.isEmpty() ? null : active.get(0);
    String flashSuccess = (String) session.getAttribute("flashSuccess");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="driver-location-url" content="<%= ctx %>/driver/lokasi">
    <title>Beranda | SWASH</title>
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

        <section class="task-card status-card">
            <label class="switch-row">
                <span class="switch-text">
                    <strong><span class="state-dot" data-online-dot></span><span data-online-label>Online</span></strong>
                    <small data-track-status data-state="off">Pelacakan mati</small>
                </span>
                <input type="checkbox" class="switch" data-setting="online">
            </label>
        </section>

        <section class="stat-grid" aria-label="Ringkasan hari ini">
            <div class="stat-box"><span>Jemput</span><strong><%= jemputCount %></strong></div>
            <div class="stat-box"><span>Antar</span><strong><%= antarCount %></strong></div>
            <div class="stat-box"><span>Selesai</span><strong><%= doneToday %></strong></div>
        </section>

        <% if (next != null) {
               String nType = taskType(next);
               double nLat = next.getLat() != null ? next.getLat() : SwashConfig.OUTLET_LAT;
               double nLng = next.getLng() != null ? next.getLng() : SwashConfig.OUTLET_LNG;
        %>
            <section class="next-card">
                <a href="<%= ctx %>/driver/peta?task=<%= next.getId() %>" class="next-link">
                    <div class="next-label">TUGAS BERIKUTNYA &middot; <%= esc(taskTime(next)) %></div>
                    <div class="next-name"><%= "jemput".equals(nType) ? "Jemput" : "Antar" %> &middot; <%= esc(next.getCustomerLabel()) %></div>
                    <div class="next-meta"><i class="bi bi-geo-alt"></i> <%= esc(next.getAddress()) %></div>
                </a>
                <div class="next-actions">
                    <a href="<%= ctx %>/driver/tugas?id=<%= next.getId() %>" class="btn btn-light">Buka tugas</a>
                    <a href="https://www.google.com/maps/dir/?api=1&destination=<%= nLat %>,<%= nLng %>" target="_blank" rel="noopener" class="btn btn-outline-light"><i class="bi bi-signpost-2"></i>Rute</a>
                </div>
            </section>
        <% } else { %>
            <div class="empty">Belum ada tugas. Admin akan menugaskan pesanan kepadamu.</div>
        <% } %>

        <% if (active.size() > 1) { %>
            <div class="card-head" style="margin-top:20px">
                <h2 class="card-title">Tugas selanjutnya</h2>
                <a href="<%= ctx %>/driver/peta" class="card-link"><i class="bi bi-map"></i> Lihat peta</a>
            </div>
            <% for (int i = 1; i < active.size(); i++) {
                   Order task = active.get(i);
                   String tType = taskType(task);
            %>
                <a href="<%= ctx %>/driver/peta?task=<%= task.getId() %>" class="task-card">
                    <div class="task-top">
                        <span class="time-pill"><%= esc(taskTime(task)) %></span>
                        <span class="chip chip-<%= tType %>"><%= "jemput".equals(tType) ? "Jemput" : "Antar" %></span>
                    </div>
                    <div class="task-name"><%= esc(task.getCustomerLabel()) %> <span class="task-code">&middot; <%= esc(task.getCode()) %></span></div>
                    <div class="task-meta"><i class="bi bi-geo-alt"></i><%= esc(task.getAddress()) %></div>
                    <div class="task-meta"><i class="bi bi-basket"></i><%= esc(task.getServiceName()) %></div>
                </a>
            <% } %>
        <% } %>
    </main>

    <%@ include file="_bottom.jspf" %>
</body>
</html>
