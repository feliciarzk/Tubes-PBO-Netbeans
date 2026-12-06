<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Detail Pesanan"; String menuAktif = "pesanan"; %>
<%@ include file="/WEB-INF/views/partials/customer_header.jspf" %>
<% Pesanan p = (Pesanan) request.getAttribute("pesanan"); %>
<header class="admin-topbar"><h1>Pesanan <%= H.e(p.getKode()) %></h1><div class="topbar-actions"><a href="<%= ctx %>/customer/pesanan" class="btn btn-ghost">Kembali</a></div></header>
<section class="panel">
    <div class="panel-heading"><h3>Status</h3><% if (Ui.telat(p)) { %><span class="order-status status-late">Terlambat</span><% } %></div>
    <% if (p.isDibatalkan()) { %><p class="status-hint">Pesanan ini sudah dibatalkan.</p><% } else { %>
    <ol class="tracker">
    <% int now = Ui.tahap(p); for (int i = 0; i < Ui.TAHAP.length; i++) { %>
        <li class="tracker-step <%= i < now ? "done" : (i == now ? "current" : "") %>">
            <div class="tracker-dot"><%= i < now ? "✓" : String.valueOf(i + 1) %></div><strong><%= Ui.TAHAP[i] %></strong>
        </li>
    <% } %>
    </ol>
    <% } %>
    <% if (Ui.target(p) != null) { %>
    <div class="eta-box <%= Ui.telat(p) ? "late" : "" %>"><span><%= p.getStatus() == StatusPesanan.SELESAI ? "Target tiba" : "Estimasi tiba" %></span><strong><%= H.tglJam(Ui.target(p)) %> WIB</strong></div>
    <% } %>
</section>
<% if (Ui.tugasJalan(p) != null) { Pesanan pesananPeta = p; %>
<section class="panel">
    <div class="panel-heading"><h3><%= Ui.tugasJalan(p).getJenis().equals("Jemput") ? "Driver menuju lokasimu" : "Cucian sedang diantar" %></h3></div>
    <%@ include file="/WEB-INF/views/partials/lacak_peta.jspf" %>
</section>
<% } %>
<% if (p.getStatus() == StatusPesanan.MENUNGGU_PEMBAYARAN && !p.isDibatalkan()) { %>
<section class="panel"><div class="bill-card">
    <div class="bill-top"><div><span>Berat × harga per kg</span><strong><%= H.kg(p.getBerat()) %> × <%= H.rp(p.getLayanan().getHargaPerKg()) %></strong></div><div><span>Total tagihan</span><strong><%= H.rp(p.getHarga()) %></strong></div></div>
    <a href="<%= ctx %>/customer/tagihan" class="btn btn-primary">Bayar Sekarang</a>
</div></section>
<% } %>
<section class="panel">
    <div class="panel-heading"><h3>Detail Pesanan</h3></div>
    <div class="detail-list">
        <div class="detail-row"><span>Layanan</span><strong><%= H.e(p.getLayanan().getNama()) %></strong></div>
        <div class="detail-row"><span>Jasa</span><strong><%= H.e(p.getTipeAntar()) %></strong></div>
        <div class="detail-row"><span>Pickup</span><strong><%= H.tgl(p.getJadwal().getTanggal()) %>, <%= H.slot(p.getJadwal().getSlot()) %> WIB</strong></div>
        <div class="detail-row"><span>Alamat</span><strong><%= H.e(p.getAlamatPickup().getAlamatLengkap()) %></strong></div>
        <div class="detail-row"><span>Berat</span><strong><%= p.getBerat() > 0 ? H.kg(p.getBerat()) : "Belum ditimbang" %></strong></div>
        <div class="detail-row"><span>Total</span><strong><%= p.getHarga() > 0 ? H.rp(p.getHarga()) : "Belum ditentukan" %></strong></div>
    </div>
</section>
<% if (p.bisaDibatalkan()) { %>
<section class="panel">
    <form method="post" action="<%= ctx %>/customer/pesanan/batal" onsubmit="return confirm('Batalkan pesanan ini?');">
        <input type="hidden" name="kode" value="<%= H.e(p.getKode()) %>">
        <button type="submit" class="btn btn-ghost">Batalkan Pesanan</button>
    </form>
</section>
<% } %>
<%@ include file="/WEB-INF/views/partials/leaflet.jspf" %>
<%@ include file="/WEB-INF/views/partials/customer_footer.jspf" %>
