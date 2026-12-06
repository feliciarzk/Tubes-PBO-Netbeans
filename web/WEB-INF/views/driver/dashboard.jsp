<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Beranda"; String menuAktif = "dashboard"; %>
<%@ include file="/WEB-INF/views/partials/driver_header.jspf" %>
<%
    List<Tugas> daftar = (List<Tugas>) request.getAttribute("tugasList");
    List<Tugas> aktif = new ArrayList<>();
    int jemput = 0, antar = 0;
    for (Tugas t : daftar) {
        if ("selesai".equals(t.getStatus())) continue;
        aktif.add(t);
        if (t instanceof TugasJemput) jemput++; else antar++;
    }
%>
<section class="task-card status-card">
    <label class="switch-row">
        <span class="switch-text"><strong><span class="state-dot is-on"></span><span data-online-label>Online</span></strong><small data-track-status data-state="searching">Mencari lokasi...</small></span>
        <input type="checkbox" class="switch" data-setting="share" aria-label="Bagikan lokasi ke admin">
    </label>
</section>
<section class="stat-grid" aria-label="Ringkasan">
    <div class="stat-box"><span>Jemput</span><strong><%= jemput %></strong></div>
    <div class="stat-box"><span>Antar</span><strong><%= antar %></strong></div>
    <div class="stat-box"><span>Selesai</span><strong><%= daftar.size() - aktif.size() %></strong></div>
</section>
<% if (aktif.isEmpty()) { %>
<div class="empty">Belum ada tugas. Admin akan menugaskan pesanan kepadamu.</div>
<% } else { Tugas n = aktif.get(0); %>
<section class="next-card">
    <a href="<%= ctx %>/driver/tugas" class="next-link">
        <div class="next-label">TUGAS BERIKUTNYA · <%= H.slot(n.getPesanan().getJadwal().getSlot()) %></div>
        <div class="next-name"><%= H.e(n.getJenis()) %> · <%= H.e(n.getPesanan().getCustomer().getNama()) %></div>
        <div class="next-meta"><i class="bi bi-geo-alt"></i> <%= H.e(n.getPesanan().getAlamatPickup().getAlamatLengkap()) %></div>
    </a>
    <div class="next-actions">
        <a href="<%= ctx %>/driver/tugas" class="btn btn-light">Buka tugas</a>
        <a href="https://www.google.com/maps/dir/?api=1&destination=<%= java.net.URLEncoder.encode(n.getPesanan().getAlamatPickup().getAlamatLengkap(), "UTF-8") %>" target="_blank" rel="noopener" class="btn btn-outline-light"><i class="bi bi-signpost-2"></i>Rute</a>
    </div>
</section>
<% } %>
<% if (aktif.size() > 1) { %>
<div class="section-head"><h2>Tugas selanjutnya</h2><a href="<%= ctx %>/driver/peta" class="back-link"><i class="bi bi-map"></i>Lihat peta</a></div>
<% for (int i = 1; i < aktif.size(); i++) { Tugas t = aktif.get(i); Pesanan p = t.getPesanan(); boolean tugasJemput = t instanceof TugasJemput; %>
<article class="task-card">
    <div class="task-top"><span class="time-pill"><%= H.slot(p.getJadwal().getSlot()) %></span><span class="chip chip-<%= tugasJemput ? "jemput" : "antar" %>"><%= H.e(t.getJenis()) %></span></div>
    <div class="task-name"><%= H.e(p.getCustomer().getNama()) %> <span class="task-code">· <%= H.e(p.getKode()) %></span></div>
    <div class="task-meta"><i class="bi bi-geo-alt"></i><%= H.e(p.getAlamatPickup().getAlamatLengkap()) %></div>
    <div class="task-meta"><i class="bi bi-basket"></i><%= H.e(p.getLayanan().getNama()) %></div>
</article>
<% } %>
<% } %>
<%@ include file="/WEB-INF/views/partials/driver_footer.jspf" %>
