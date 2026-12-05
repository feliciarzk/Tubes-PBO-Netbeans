<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="swash.profil.User" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    User d = (User) session.getAttribute("user");
    String dName = (d != null && d.getName() != null) ? d.getName() : "Driver";
    String dCode = (d != null && d.getCode() != null && !d.getCode().trim().isEmpty()) ? d.getCode() : "DR-001";
    String dPhone = (d != null && d.getPhone() != null && !d.getPhone().trim().isEmpty()) ? d.getPhone() : "-";
    String dVehicle = (d != null && d.getVehicle() != null && !d.getVehicle().trim().isEmpty()) ? d.getVehicle() : "-";
    String dPlate = (d != null && d.getPlate() != null && !d.getPlate().trim().isEmpty()) ? d.getPlate() : "-";
    String initial = dName.isEmpty() ? "D" : dName.substring(0, 1).toUpperCase();
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="driver-location-url" content="<%= ctx %>/driver/lokasi">
    <title>Profil | SWASH</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/driver.css">
</head>
<body>
    <%@ include file="_header.jspf" %>

    <main class="driver-wrap">
        <h1 class="page-title">Profil</h1>
        <p class="page-sub">Data diri dan kendaraan kamu.</p>

        <article class="task-card profile-card">
            <div class="profile-head">
                <div class="profile-avatar"><%= initial %></div>
                <div>
                    <div class="profile-name"><%= esc(dName) %></div>
                    <div class="profile-code"><%= esc(dCode) %></div>
                </div>
            </div>

            <div class="info-row"><span>Nama</span><strong><%= esc(dName) %></strong></div>
            <div class="info-row"><span>ID driver</span><strong><%= esc(dCode) %></strong></div>
            <div class="info-row"><span>No. HP</span><strong><%= esc(dPhone) %></strong></div>
            <div class="info-row"><span>Kendaraan</span><strong><%= esc(dVehicle) %></strong></div>
            <div class="info-row"><span>Plat nomor</span><strong><%= esc(dPlate) %></strong></div>
            <p class="note">Data profil diatur oleh admin. Hubungi admin kalau ada yang perlu diubah.</p>

            <form method="POST" action="<%= ctx %>/logout" class="logout-form">
                <button type="submit" class="logout-btn">Keluar</button>
            </form>
        </article>
    </main>

    <%@ include file="_bottom.jspf" %>
</body>
</html>
