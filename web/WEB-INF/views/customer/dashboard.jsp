<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Dashboard"; String menuAktif = "dashboard"; %>
<%@ include file="/WEB-INF/views/partials/customer_header.jspf" %>
<%
    List<Pesanan> daftar = (List<Pesanan>) request.getAttribute("pesananList");
    List<Pesanan> berjalan = new ArrayList<>();
    double perluBayar = 0;
    for (Pesanan p : daftar) {
        if (p.isDibatalkan() || p.getStatus() == StatusPesanan.SELESAI) continue;
        berjalan.add(p);
        if (p.getStatus() == StatusPesanan.MENUNGGU_PEMBAYARAN) perluBayar += p.getHarga();
    }
    Pesanan lacak = berjalan.isEmpty() ? null : berjalan.get(berjalan.size() - 1);
    Pesanan terdekat = null;
    for (Pesanan p : berjalan) {
        if (p.getStatus() == StatusPesanan.MENUNGGU_PICKUP
                && (terdekat == null || p.getJadwal().getTanggal().before(terdekat.getJadwal().getTanggal()))) terdekat = p;
    }
%>
<header class="admin-topbar"><h1>Dashboard</h1></header>
<section class="welcome-section">
    <h2>Halo, Pelanggan!</h2>
    <a href="<%= ctx %>/customer/pesanan/baru" class="primary-button">Buat Pesanan</a>
</section>
<section class="stats-grid">
    <article class="stat-card"><div class="stat-heading"><span>Pesanan Aktif</span></div><strong class="stat-value"><%= berjalan.size() %></strong></article>
    <article class="stat-card"><div class="stat-heading"><span>Jadwal Terdekat</span></div><strong class="stat-value stat-money"><%= terdekat == null ? "-" : H.tgl(terdekat.getJadwal().getTanggal()) %></strong><% if (terdekat != null) { %><p><%= H.slot(terdekat.getJadwal().getSlot()) %> WIB</p><% } %></article>
    <article class="stat-card"><div class="stat-heading"><span>Perlu Dibayar</span></div><strong class="stat-value stat-money"><%= perluBayar > 0 ? H.rp(perluBayar) : "Rp0" %></strong></article>
    <article class="stat-card"><div class="stat-heading"><span>Total Pesanan</span></div><strong class="stat-value"><%= daftar.size() %></strong></article>
</section>
<% if (lacak != null) { %>
<section class="dashboard-grid">
    <article class="panel">
        <div class="panel-heading"><div><h3>Lacak Pesananmu</h3></div>
            <div class="trip-badges">
                <% if (Ui.telat(lacak)) { %><span class="order-status status-late">Terlambat</span><% } %>
                <span class="order-status <%= Ui.kelas(lacak) %>"><%= H.e(Ui.label(lacak)) %></span>
            </div>
        </div>
        <div class="order-summary">
            <div><strong><%= H.e(lacak.getKode()) %></strong><span><%= H.e(lacak.getLayanan().getNama()) %> · <%= H.e(lacak.getTipeAntar()) %></span></div>
            <div><span><%= Ui.target(lacak) == null ? "Jadwal" : "Estimasi tiba" %></span>
                <strong><%= Ui.target(lacak) == null ? H.tgl(lacak.getJadwal().getTanggal()) + ", " + H.slot(lacak.getJadwal().getSlot()) : H.tglJam(Ui.target(lacak)) %></strong></div>
        </div>
        <ol class="tracker">
        <% int now = Ui.tahap(lacak); for (int i = 0; i < Ui.TAHAP.length; i++) { %>
            <li class="tracker-step <%= i < now ? "done" : (i == now ? "current" : "") %>">
                <div class="tracker-dot"><%= i < now ? "✓" : String.valueOf(i + 1) %></div><strong><%= Ui.TAHAP[i] %></strong>
            </li>
        <% } %>
        </ol>
        <% if (lacak.getStatus() == StatusPesanan.MENUNGGU_PEMBAYARAN) { %>
        <div class="bill-card">
            <div class="bill-top"><div><span>Berat cucian</span><strong><%= H.kg(lacak.getBerat()) %></strong></div><div><span>Total tagihan</span><strong><%= H.rp(lacak.getHarga()) %></strong></div></div>
            <a href="<%= ctx %>/customer/tagihan" class="btn btn-primary">Bayar Sekarang</a>
        </div>
        <% } %>
    </article>
    <article class="panel">
        <div class="panel-heading"><div><h3>Detail Pesanan</h3></div></div>
        <div class="detail-list">
            <div class="detail-row"><span>Layanan</span><strong><%= H.e(lacak.getLayanan().getNama()) %></strong></div>
            <div class="detail-row"><span>Jenis</span><strong><%= H.e(lacak.getTipeAntar()) %></strong></div>
            <div class="detail-row"><span>Jadwal</span><strong><%= H.tgl(lacak.getJadwal().getTanggal()) %> · <%= H.slot(lacak.getJadwal().getSlot()) %></strong></div>
            <div class="detail-row"><span>Alamat</span><strong><%= H.e(lacak.getAlamatPickup().getAlamatLengkap()) %></strong></div>
            <div class="detail-row"><span>Berat</span><strong><%= H.kg(lacak.getBerat()) %></strong></div>
            <div class="detail-row"><span>Tagihan</span><strong><%= H.rp(lacak.getHarga()) %></strong></div>
        </div>
    </article>
</section>
<% } %>
<section class="panel orders-panel">
    <div class="panel-heading orders-heading"><div><h3>Pesanan Berjalan</h3></div><a href="<%= ctx %>/customer/pesanan" class="text-action">Semua Pesanan</a></div>
    <% if (berjalan.isEmpty()) { %><p class="status-hint">Belum ada pesanan berjalan.</p><% } else { %>
    <div class="table-responsive"><table class="orders-table">
        <thead><tr><th>ID Pesanan</th><th>Layanan</th><th>Jenis</th><th>Tanggal</th><th>Total</th><th>Status</th><th>Aksi</th></tr></thead>
        <tbody>
        <% for (Pesanan p : berjalan) { %>
        <tr><td class="order-id"><%= H.e(p.getKode()) %></td><td><%= H.e(p.getLayanan().getNama()) %></td><td><%= H.e(p.getTipeAntar()) %></td>
            <td><%= H.tgl(p.getJadwal().getTanggal()) %></td><td><%= p.getHarga() > 0 ? H.rp(p.getHarga()) : "Belum ditentukan" %></td>
            <td><span class="order-status <%= Ui.kelas(p) %>"><%= H.e(Ui.label(p)) %></span></td>
            <td><a href="<%= ctx %>/customer/pesanan/detail?kode=<%= H.e(p.getKode()) %>" class="text-action">Detail</a></td></tr>
        <% } %>
        </tbody>
    </table></div>
    <% } %>
</section>
<%@ include file="/WEB-INF/views/partials/customer_footer.jspf" %>
