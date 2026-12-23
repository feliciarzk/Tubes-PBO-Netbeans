<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Pembayaran"; String menuAktif = "pembayaran"; %>
<%@ include file="/WEB-INF/views/partials/admin_header.jspf" %>
<%
    List<Pesanan> daftar = new ArrayList<>((List<Pesanan>) request.getAttribute("pesananList"));
    daftar.removeIf(p -> p.getTagihan() == null);
    daftar.sort((x, y) -> y.getTagihan().getTanggal().compareTo(x.getTagihan().getTanggal()));
    int lunas = 0, menunggu = 0;
    double pendapatan = 0;
    for (Pesanan p : daftar) {
        Tagihan t = p.getTagihan();
        if (t.isLunas()) { lunas++; pendapatan += t.getTotal(); }
        else if (!p.isDibatalkan()) menunggu++;
    }
%>
<section class="welcome-section"><div><p class="welcome-label">TRANSAKSI</p><h2>Data Pembayaran</h2><p>Pantau status pembayaran tiap transaksi.</p></div></section>
<section class="stats-grid"><article class="stat-card"><div class="stat-heading"><span>Total Transaksi</span></div><strong class="stat-value"><%= daftar.size() %></strong><p>Transaksi tercatat</p></article>
<article class="stat-card"><div class="stat-heading"><span>Sudah Lunas</span></div><strong class="stat-value"><%= lunas %></strong><p>Pembayaran diterima</p></article>
<article class="stat-card"><div class="stat-heading"><span>Belum Lunas</span></div><strong class="stat-value"><%= menunggu %></strong><p>Menunggu pembayaran pelanggan</p></article>
<article class="stat-card"><div class="stat-heading"><span>Pendapatan Lunas</span></div><strong class="stat-value stat-money"><%= pendapatan > 0 ? H.rp(pendapatan) : "Rp0" %></strong><p>Dari pembayaran lunas</p></article>
</section>
<section class="panel orders-panel"><div class="panel-heading orders-heading"><div><span class="panel-eyebrow">RIWAYAT TRANSAKSI</span><h3>Daftar Pembayaran</h3></div>
<input type="search" class="od-search" id="odSearch" placeholder="Cari pesanan, pelanggan, atau status" aria-label="Cari pembayaran"></div>
<div class="table-responsive"><table class="orders-table orders-fit"><thead><tr><th>ID Transaksi</th><th>ID Pesanan</th><th>Pelanggan</th><th>Metode</th><th>Total</th><th>Tanggal</th><th>Status</th></tr></thead><tbody>
<% for (Pesanan p : daftar) {
       Tagihan t = p.getTagihan();
       String kode = H.e(p.getKode());
       String status = t.isLunas() ? "Lunas" : p.isDibatalkan() ? "Dibatalkan" : "Menunggu";
       String kelas = t.isLunas() ? "status-complete" : p.isDibatalkan() ? "status-late" : "status-waiting";
%>
<tr data-row><td>TRX-<%= String.format("%04d", t.getId()) %></td><td class="order-id"><%= kode %></td><td class="cell-wrap"><%= H.e(p.getCustomer().getNama()) %></td><td class="cell-wrap"><%= H.e(t.getMetode()) %></td><td><%= H.rp(t.getTotal()) %></td><td><%= H.format(t.getTanggal(), "dd MMM yyyy") %></td><td><span class="order-status <%= kelas %>"><%= status %></span></td></tr>
<% } %></tbody></table></div>
</section>
<script>
(function () {
    var cari = document.getElementById('odSearch');
    cari.addEventListener('input', function () {
        var q = cari.value.toLowerCase();
        document.querySelectorAll('[data-row]').forEach(function (r) { r.hidden = r.textContent.toLowerCase().indexOf(q) < 0; });
    });
})();
</script>
<%@ include file="/WEB-INF/views/partials/admin_footer.jspf" %>
