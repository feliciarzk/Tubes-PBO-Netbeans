<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, swash.config.SwashConfig, swash.pesanan.Order" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    private String jsEsc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", "");
    }
%>
<%
    String ctx = request.getContextPath();
    List<Order> tasks = (List<Order>) request.getAttribute("tasks");
    int focusId = 0;
    try { focusId = Integer.parseInt(request.getParameter("task")); } catch (Exception ignored) {}
    Order focus = null;

    StringBuilder json = new StringBuilder();
    json.append("{\"outlet\":{\"lat\":").append(SwashConfig.OUTLET_LAT).append(",\"lng\":").append(SwashConfig.OUTLET_LNG).append("},\"tasks\":[");
    boolean first = true;
    int idx = 0;
    if (tasks != null) {
        for (Order o : tasks) {
            if ("selesai".equals(o.getStatus())) continue;
            if (o.getId() == focusId) focus = o;
            double lat = o.getLat() != null ? o.getLat() : (SwashConfig.OUTLET_LAT - 0.008 - idx * 0.004);
            double lng = o.getLng() != null ? o.getLng() : (SwashConfig.OUTLET_LNG + 0.005 + idx * 0.003);
            String type = "diantar".equals(o.getStatus()) ? "antar" : "jemput";
            String time = (o.getPickupTime() != null && !o.getPickupTime().trim().isEmpty()) ? o.getPickupTime() : "09.00";
            if (!first) json.append(",");
            first = false;
            json.append("{\"id\":").append(o.getId())
                .append(",\"code\":\"").append(jsEsc(o.getCode())).append("\"")
                .append(",\"customer\":\"").append(jsEsc(o.getCustomerLabel())).append("\"")
                .append(",\"address\":\"").append(jsEsc(o.getAddress())).append("\"")
                .append(",\"type\":\"").append(type).append("\"")
                .append(",\"time\":\"").append(jsEsc(time)).append("\"")
                .append(",\"lat\":").append(lat)
                .append(",\"lng\":").append(lng)
                .append(",\"url\":\"").append(jsEsc(ctx + "/driver/tugas?id=" + o.getId())).append("\"}");
            idx++;
        }
    }
    json.append("]}");

    String focusJson = "null";
    if (focus != null) {
        double fLat = focus.getLat() != null ? focus.getLat() : SwashConfig.OUTLET_LAT - 0.008;
        double fLng = focus.getLng() != null ? focus.getLng() : SwashConfig.OUTLET_LNG + 0.005;
        focusJson = "{\"id\":" + focus.getId() + ",\"lat\":" + fLat + ",\"lng\":" + fLng + "}";
    }
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="driver-location-url" content="<%= ctx %>/driver/lokasi">
    <title>Peta | SWASH</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/driver.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.css">
</head>
<body>
    <%@ include file="_header.jspf" %>

    <main class="driver-wrap">
        <div class="card-head">
            <h1 class="page-title">Peta</h1>
            <span data-track-status data-state="off">Pelacakan mati</span>
        </div>

        <% if (focus != null) {
               String fType = "diantar".equals(focus.getStatus()) ? "antar" : "jemput";
               String fTime = (focus.getPickupTime() != null && !focus.getPickupTime().trim().isEmpty()) ? focus.getPickupTime() : "09.00";
               double fLat = focus.getLat() != null ? focus.getLat() : SwashConfig.OUTLET_LAT - 0.008;
               double fLng = focus.getLng() != null ? focus.getLng() : SwashConfig.OUTLET_LNG + 0.005;
        %>
            <article class="task-card focus-card">
                <div class="task-top">
                    <span class="time-pill"><%= esc(fTime) %></span>
                    <span class="chip chip-<%= fType %>"><%= "jemput".equals(fType) ? "Jemput" : "Antar" %></span>
                </div>
                <div class="task-name"><%= esc(focus.getCustomerLabel()) %> <span class="task-code">&middot; <%= esc(focus.getCode()) %></span></div>
                <div class="task-meta"><i class="bi bi-geo-alt"></i><%= esc(focus.getAddress()) %></div>
                <div class="action-grid">
                    <a href="<%= ctx %>/driver/tugas?id=<%= focus.getId() %>" class="btn btn-primary">Buka tugas</a>
                    <a href="https://www.google.com/maps/dir/?api=1&destination=<%= fLat %>,<%= fLng %>" target="_blank" rel="noopener" class="btn btn-ghost"><i class="bi bi-signpost-2"></i>Rute</a>
                </div>
            </article>
        <% } %>

        <div class="map-wrap">
            <div id="fullMap" class="map-box is-tall" data-map="<%= esc(json.toString()) %>"></div>
            <button type="button" class="map-fab" data-action="locate" aria-label="Ke posisiku">
                <i class="bi bi-crosshair"></i>
            </button>
        </div>

        <div class="map-legend">
            <span><i class="lg-jemput"></i>Jemput</span><span><i class="lg-antar"></i>Antar</span>
            <span><i class="lg-outlet"></i>Outlet</span><span><i class="lg-me"></i>Posisimu</span>
        </div>
    </main>

    <%@ include file="_bottom.jspf" %>
    <script src="https://cdn.jsdelivr.net/npm/leaflet@1.9.4/dist/leaflet.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            var focus = <%= focusJson %>;
            var map = null;

            L.Map.addInitHook(function () { map = this; });

            SwashDriver.initMap(document.getElementById('fullMap'), { zoomControl: true });

            if (map && focus) {
                map.setView([focus.lat, focus.lng], 17, { animate: false });
                L.circleMarker([focus.lat, focus.lng], {
                    radius: 24, color: '#08a5a5', weight: 3, fillColor: '#08a5a5', fillOpacity: .15
                }).addTo(map);
            }
        });
    </script>
</body>
</html>
