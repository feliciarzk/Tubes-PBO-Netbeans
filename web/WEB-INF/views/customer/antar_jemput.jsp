<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Antar Jemput"; String menuAktif = "antar-jemput"; %>
<%@ include file="/WEB-INF/views/partials/customer_header.jspf" %>
<%
    List<Pesanan> daftar = (List<Pesanan>) request.getAttribute("pesananList");
    int jumlah = 0;
%>
<header class="admin-topbar"><h1>Antar Jemput</h1></header>
<% for (Pesanan p : daftar) {
    if (p.isDibatalkan() || p.getStatus() == StatusPesanan.SELESAI) continue;
    jumlah++;
    Tugas tugas = null;
    for (Tugas t : p.getDaftarTugas()) { if (!"selesai".equals(t.getStatus())) tugas = t; }
%>
<section class="panel trip-card">
    <div class="trip-head">
        <div class="order-id"><%= H.e(p.getKode()) %><br><small><%= H.e(p.getLayanan().getNama()) %></small></div>
        <div class="trip-badges"><% if (Ui.telat(p)) { %><span class="order-status status-late">Terlambat</span><% } %><span class="order-status <%= Ui.kelas(p) %>"><%= H.e(Ui.label(p)) %></span></div>
    </div>
    <div class="stepper" aria-label="Progres pesanan">
    <% for (StatusPesanan s : StatusPesanan.values()) { %><span class="<%= s.ordinal() <= p.getStatus().ordinal() ? "done" : "" %>" title="<%= H.e(Ui.label(s)) %>"></span><% } %>
    </div>
    <% if (Ui.target(p) != null) { %>
    <div class="eta-box <%= Ui.telat(p) ? "late" : "" %>"><span>Estimasi diantar</span><strong><%= H.format(Ui.target(p), "EEEE, dd MMM yyyy, HH.mm") %> WIB</strong><% if (Ui.telat(p)) { %><small>Terlambat <%= Ui.selisih(Ui.target(p)) %> dari target.</small><% } %></div>
    <% } else { %><p class="eta-note">Diantar 1 hari setelah pembayaran.</p><% } %>
    <% if (p.getStatus() == StatusPesanan.MENUNGGU_PEMBAYARAN) { %>
    <div class="pay-note"><span>Berat <%= H.kg(p.getBerat()) %>, total <%= H.rp(p.getHarga()) %>.</span><a href="<%= ctx %>/customer/tagihan" class="btn btn-primary btn-sm">Bayar sekarang</a></div>
    <% } %>
    <% if (p.getStatus() == StatusPesanan.MENUNGGU_PICKUP) { %>
    <p>Jemput: <%= H.tgl(p.getJadwal().getTanggal()) %>, <%= H.slot(p.getJadwal().getSlot()) %> WIB<br><small><%= H.e(p.getAlamatPickup().getAlamatLengkap()) %></small></p>
    <% } %>
    <% Pesanan pesananPeta = p; %>
    <%@ include file="/WEB-INF/views/partials/lacak_peta.jspf" %>
    <% if (tugas != null) { String wa = Ui.wa(tugas.getDriver().getPhone()); %>
    <div class="driver-card">
        <div class="driver-avatar"><%= H.e(Ui.inisial(tugas.getDriver().getNama())) %></div>
        <div class="driver-info"><strong><%= H.e(tugas.getDriver().getNama()) %></strong><br><small>Driver SWASH · ditugaskan admin</small></div>
        <% if (!wa.isEmpty()) { %>
        <div class="driver-actions">
            <a href="https://wa.me/<%= wa %>" target="_blank" rel="noopener" class="btn btn-ghost btn-sm">Chat</a>
            <a href="tel:<%= H.e(tugas.getDriver().getPhone()) %>" class="btn btn-primary btn-sm">Telepon</a>
        </div>
        <% } %>
    </div>
    <% } %>
    <div class="trip-links"><a href="<%= ctx %>/customer/pesanan/detail?kode=<%= H.e(p.getKode()) %>" class="text-action">Detail pesanan</a></div>
</section>
<% } %>
<% if (jumlah == 0) { %>
<section class="panel"><p>Belum ada pesanan yang sedang berjalan.</p><a href="<%= ctx %>/customer/pesanan/baru" class="btn btn-primary">Buat pesanan</a></section>
<% } %>
<%@ include file="/WEB-INF/views/partials/leaflet.jspf" %>
<%@ include file="/WEB-INF/views/partials/customer_footer.jspf" %>
