<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Dashboard"; String menuAktif = "dashboard"; %>
<%@ include file="/WEB-INF/views/partials/admin_header.jspf" %>
<%
    List<Pesanan> daftar = (List<Pesanan>) request.getAttribute("pesananList");
    List<Pesanan> perlu = new ArrayList<>();
    List<Tugas> jadwalAktif = new ArrayList<>();
    int berjalan = 0, selesai = 0;
    String[] namaStatus = {"Menunggu", "Diproses", "Diantar", "Selesai"};
    String[] warna = {"#e6a21a", "#3d6fd1", "#7c5cd1", "#18a572"};
    int[] jumlah = new int[4];
    for (Pesanan p : daftar) {
        for (Tugas t : p.getDaftarTugas()) {
            if (!"selesai".equals(t.getStatus()) && !p.isDibatalkan()) jadwalAktif.add(t);
        }
        if (p.isDibatalkan()) continue;
        StatusPesanan st = p.getStatus();
        jumlah[st == StatusPesanan.DIPROSES ? 1 : st == StatusPesanan.DIANTAR ? 2 : st == StatusPesanan.SELESAI ? 3 : 0]++;
        if (st == StatusPesanan.SELESAI) selesai++;
        else if (Ui.perluTindakan(p)) perlu.add(p);
        else berjalan++;
    }
    List<Pesanan> terbaru = new ArrayList<>(daftar);
    terbaru.sort((x, y) -> y.getWaktuDibuat().compareTo(x.getWaktuDibuat()));

    // Pendapatan lunas: 7 hari terakhir dan 4 minggu terakhir, masing-masing dibanding periode sebelumnya
    Calendar besok = Calendar.getInstance();
    besok.set(Calendar.HOUR_OF_DAY, 0); besok.set(Calendar.MINUTE, 0); besok.set(Calendar.SECOND, 0); besok.set(Calendar.MILLISECOND, 0);
    besok.add(Calendar.DATE, 1);
    double[][] harian = new double[2][7];
    double[][] mingguan = new double[2][4];
    for (Pesanan p : daftar) {
        Tagihan t = p.getTagihan();
        if (t == null || !t.isLunas()) continue;
        long umur = Math.floorDiv(besok.getTimeInMillis() - t.getWaktuBayar().getTime() - 1, 86400000L);
        if (umur >= 0 && umur < 14) harian[(int) (umur / 7)][6 - (int) (umur % 7)] += t.getTotal();
        if (umur >= 0 && umur < 56) mingguan[(int) (umur / 28)][3 - (int) (umur % 28 / 7)] += t.getTotal();
    }
    String[] labelHari = new String[7];
    for (int i = 0; i < 7; i++) {
        Calendar c = (Calendar) besok.clone(); c.add(Calendar.DATE, i - 7);
        labelHari[i] = H.format(c.getTime(), "EEE");
    }
%>
<section class="welcome-section"><div><p class="welcome-label">SELAMAT DATANG</p><h2>Halo, <%= H.e(me.getNama()) %>.</h2><p>Ada <%= perlu.size() %> pesanan yang perlu ditindaklanjuti.</p></div><a href="<%= ctx %>/admin/pesanan" class="primary-button">Lihat Pesanan</a></section>
<section class="stats-grid">
<article class="stat-card"><div class="stat-heading"><span>Total Pesanan</span></div><strong class="stat-value"><%= daftar.size() %></strong><p>Seluruh pesanan tercatat</p></article>
<article class="stat-card"><div class="stat-heading"><span>Perlu Tindakan</span></div><strong class="stat-value"><%= perlu.size() %></strong><p>Konfirmasi pesanan dan verifikasi</p></article>
<article class="stat-card"><div class="stat-heading"><span>Sedang Berjalan</span></div><strong class="stat-value"><%= berjalan %></strong><p>Pickup, bayar, proses, dan antar</p></article>
<article class="stat-card"><div class="stat-heading"><span>Selesai</span></div><strong class="stat-value"><%= selesai %></strong><p>Pesanan telah selesai</p></article>
</section>
<section class="dashboard-grid">
<article class="panel orders-panel"><div class="panel-heading orders-heading"><div><span class="panel-eyebrow">ANTRIAN</span><h3>Perlu Tindakan</h3></div><a href="<%= ctx %>/admin/pesanan" class="text-action">Semua Pesanan</a></div>
<% if (perlu.isEmpty()) { %><p class="od-empty">Tidak ada pesanan yang perlu tindakan.</p><% } else { %>
<div class="table-responsive"><table class="orders-table orders-fit"><thead><tr><th>Pesanan</th><th>Pelanggan</th><th>Jenis</th><th>Status</th><th>Aksi</th></tr></thead><tbody>
<% for (Pesanan p : perlu) { %>
<tr><td class="order-id"><%= H.e(p.getKode()) %></td><td><%= H.e(p.getCustomer().getNama()) %></td><td><%= Ui.jenis(p) %></td><td><span class="order-status <%= Ui.kelasAdmin(p) %>"><%= Ui.labelAdmin(p) %></span></td>
<td><a class="od-btn" href="<%= ctx %>/admin/pesanan?aksi=<%= H.e(p.getKode()) %>"><%= H.e(Ui.aksiAdmin(p)) %></a></td></tr>
<% } %></tbody></table></div>
<% } %>
</article>
<article class="panel"><div class="panel-heading"><div><span class="panel-eyebrow">HARI INI</span><h3>Jadwal Driver</h3></div><a href="<%= ctx %>/admin/jadwal" class="text-action">Semua</a></div>
<div class="schedule-list">
<% for (Tugas t : jadwalAktif.subList(0, Math.min(3, jadwalAktif.size()))) { String slot = t.getPesanan().getJadwal().getSlot(); %>
<div class="schedule-item"><span class="schedule-time"><%= slot == null ? "-" : slot.split("-")[0] %></span><div><strong><%= Ui.jenis(t.getPesanan()) %> · <%= H.e(t.getPesanan().getCustomer().getNama()) %></strong><small>Driver: <%= H.e(t.getDriver().getNama()) %></small></div></div>
<% } %>
<% if (jadwalAktif.isEmpty()) { %><p class="od-empty">Belum ada tugas driver yang aktif.</p><% } %>
</div>
</article>
</section>
<section class="panel income-panel"><div class="panel-heading"><div><span class="panel-eyebrow">PENDAPATAN</span><h3>Grafik Pendapatan</h3></div>
    <div class="od-seg" role="group" aria-label="Periode grafik"><button type="button" class="active" data-chart="minggu">Minggu</button><button type="button" data-chart="bulan">Bulan</button></div></div>
<%
    String[] kunci = {"minggu", "bulan"};
    double[][][] seri = {harian, mingguan};
    String[][] label = {labelHari, {"Mgg 1", "Mgg 2", "Mgg 3", "Mgg 4"}};
    for (int g = 0; g < 2; g++) {
        double[] kini = seri[g][0], lalu = seri[g][1];
        int n = kini.length;
        double total = 0, sebelum = 0, puncak = 1;
        for (int i = 0; i < n; i++) { total += kini[i]; sebelum += lalu[i]; puncak = Math.max(puncak, Math.max(kini[i], lalu[i])); }
        double langkah = Math.pow(10, Math.floor(Math.log10(Math.max(puncak, 4000) / 4)));
        double satu = Math.ceil(Math.max(puncak, 4000) / 4 / langkah) * langkah;
        double atas = satu * 4;
        double lebar = 1040.0 / n;
        StringBuilder garis = new StringBuilder();
        for (int i = 0; i < n; i++) garis.append(String.format(Locale.US, "%.1f,%.1f ", 60 + lebar * i + lebar / 2, 210 - lalu[i] / atas * 200));
%>
    <div data-panel="<%= kunci[g] %>" <%= g == 0 ? "" : "hidden" %>>
        <p class="income-total"><strong><%= total > 0 ? H.rp(total) : "Rp0" %></strong>
        <% if (sebelum > 0) { double ubah = (total - sebelum) / sebelum * 100; %>
            <span class="<%= ubah >= 0 ? "up" : "down" %>"><%= ubah >= 0 ? "Naik" : "Turun" %> <%= String.format(new Locale("id", "ID"), "%.1f", Math.abs(ubah)) %>% dari periode sebelumnya</span>
        <% } else { %><span>Belum ada data periode sebelumnya</span><% } %></p>
        <svg class="income-chart" viewBox="0 0 1110 240" role="img" aria-label="Grafik pendapatan <%= kunci[g] %> ini dibanding periode sebelumnya">
        <% for (int i = 0; i <= 4; i++) { double y = 210 - i * 50; %>
            <line class="grid" x1="60" x2="1100" y1="<%= y %>" y2="<%= y %>"/><text x="50" y="<%= y + 4 %>" text-anchor="end"><%= Ui.rpSingkat(satu * i).substring(2) %></text>
        <% } %>
        <% for (int i = 0; i < n; i++) { double tinggi = kini[i] / atas * 200, tengah = 60 + lebar * i + lebar / 2; %>
            <rect class="bar-now" x="<%= tengah - 22 %>" y="<%= 210 - tinggi %>" width="44" height="<%= tinggi %>" rx="6"><title><%= label[g][i] %>: <%= kini[i] > 0 ? H.rp(kini[i]) : "Rp0" %></title></rect>
            <text x="<%= tengah %>" y="232" text-anchor="middle"><%= label[g][i] %></text>
        <% } %>
            <polyline class="line-prev" points="<%= garis.toString().trim() %>"/>
        </svg>
    </div>
<% } %>
    <div class="income-legend"><span><i class="now"></i>Periode ini</span><span><i class="prev"></i>Periode sebelumnya</span></div>
    <p class="demo-note">Data pesanan masih contoh untuk keperluan tampilan.</p>
</section>
<%
    int semuaStatus = 0;
    for (int n : jumlah) semuaStatus += n;
    StringBuilder irisan = new StringBuilder();
    double mulai = 0;
    for (int i = 0; i < 4; i++) {
        double akhir = mulai + (semuaStatus == 0 ? 0 : jumlah[i] * 100.0 / semuaStatus);
        irisan.append(i > 0 ? "," : "").append(warna[i]).append(' ').append(String.format(Locale.US, "%.2f%% %.2f%%", mulai, akhir));
        mulai = akhir;
    }
%>
<section class="dashboard-grid">
<article class="panel orders-panel"><div class="panel-heading orders-heading"><div><span class="panel-eyebrow">AKTIVITAS TERBARU</span><h3>Pesanan Terbaru</h3></div><a href="<%= ctx %>/admin/pesanan" class="text-action">Semua Pesanan</a></div>
<div class="table-responsive"><table class="orders-table orders-fit"><thead><tr><th>ID Pesanan</th><th>Pelanggan</th><th>Layanan</th><th>Jadwal</th><th>Total</th><th>Status</th></tr></thead><tbody>
<% for (Pesanan p : terbaru.subList(0, Math.min(6, terbaru.size()))) { %>
<tr><td class="order-id"><%= H.e(p.getKode()) %></td><td><div class="customer-cell"><span class="customer-avatar"><%= H.e(Ui.inisial(p.getCustomer().getNama())) %></span><span class="cell-wrap"><%= H.e(p.getCustomer().getNama()) %></span></div></td><td class="cell-wrap"><%= H.e(p.getLayanan().getNama()) %></td><td><%= H.format(p.getJadwal().getTanggal(), "dd MMM yyyy") %></td><td><%= H.rp(p.getHarga()) %></td><td class="cell-wrap"><span class="order-status <%= Ui.kelasAdmin(p) %>"><%= Ui.labelAdmin(p) %></span></td></tr>
<% } %></tbody></table></div>
</article>
<article class="panel"><div class="panel-heading"><div><span class="panel-eyebrow">STATUS</span><h3>Status Pesanan</h3></div></div>
    <div class="sc">
        <div class="sc-donut" style="background:conic-gradient(<%= irisan %>)"><div class="sc-center"><strong><%= semuaStatus %></strong><span>pesanan</span></div></div>
        <ul class="sc-legend">
        <% for (int i = 0; i < 4; i++) { %>
            <li><span class="sc-dot" style="background:<%= warna[i] %>"></span><span><%= namaStatus[i] %></span><strong><%= jumlah[i] %></strong><small><%= semuaStatus == 0 ? 0 : Math.round(jumlah[i] * 100.0 / semuaStatus) %>%</small></li>
        <% } %>
        </ul>
    </div>
</article>
</section>
<script>
(function () {
    var tombol = document.querySelectorAll('[data-chart]');
    tombol.forEach(function (b) { b.addEventListener('click', function () {
        tombol.forEach(function (x) { x.classList.toggle('active', x === b); });
        document.querySelectorAll('[data-panel]').forEach(function (p) { p.hidden = p.dataset.panel !== b.dataset.chart; });
    }); });
})();
</script>
<%@ include file="/WEB-INF/views/partials/admin_footer.jspf" %>
