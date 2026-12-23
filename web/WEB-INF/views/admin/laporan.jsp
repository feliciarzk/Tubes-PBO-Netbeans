<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Laporan"; String menuAktif = "laporan"; %>
<%@ include file="/WEB-INF/views/partials/admin_header.jspf" %>
<%
    admin.Laporan lap = (admin.Laporan) request.getAttribute("laporan");
    admin.Laporan uang = (admin.Laporan) request.getAttribute("pendapatan");
    Date acuan = (Date) request.getAttribute("acuan");
    List<Driver> drivers = (List<Driver>) request.getAttribute("driverList");
    String periode = lap.getPeriode();
    Date[] r = lap.rentang();
    String judul = "hari".equals(periode) ? H.format(acuan, "EEEE, d MMMM yyyy")
            : "minggu".equals(periode) ? H.format(r[0], "d MMM") + " - " + H.format(new Date(r[1].getTime() - 1), "d MMM yyyy")
            : "bulan".equals(periode) ? H.format(acuan, "MMMM yyyy") : "Tahun " + H.format(acuan, "yyyy");
    String tanggal = new java.text.SimpleDateFormat("yyyy-MM-dd").format(acuan);
    String sebutan = "hari".equals(periode) ? "Hari Ini" : "minggu".equals(periode) ? "Minggu Ini" : "bulan".equals(periode) ? "Bulan Ini" : "Tahun Ini";
    int online = 0, selesai = 0, batal = 0, proses = 0, tungguBayar = 0;
    double belumBayar = 0, kg = 0;
    Map<String, double[]> layanan = new LinkedHashMap<>();
    Map<String, Integer> status = new LinkedHashMap<>();
    Map<String, Integer> jasa = new LinkedHashMap<>();
    Map<String, double[]> metode = new LinkedHashMap<>();
    for (Pesanan p : lap.getDaftarPesanan()) {
        status.merge(Ui.labelAdmin(p), 1, Integer::sum);
        if (p.isDibatalkan()) { batal++; continue; }
        if (!p.isOffline()) online++;
        if (p.getStatus() == StatusPesanan.SELESAI) selesai++;
        else if (p.getStatus() == StatusPesanan.MENUNGGU_PEMBAYARAN) tungguBayar++;
        else proses++;
        kg += p.getBerat();
        double[] l = layanan.computeIfAbsent(p.getLayanan().getNama(), k -> new double[3]);
        l[0]++; l[1] += p.getBerat();
        jasa.merge(p.getTipeAntar(), 1, Integer::sum);
        Tagihan t = p.getTagihan();
        if (t != null && t.isLunas()) {
            l[2] += t.getTotal();
            double[] m = metode.computeIfAbsent(t.getMetode(), k -> new double[2]);
            m[0]++; m[1] += t.getTotal();
        } else if (t != null) {
            belumBayar += t.getTotal();
        }
    }
    int total = lap.hitungJumlahPesanan();
    double lunas = uang.hitungPendapatan();
    int transaksi = uang.hitungJumlahPesanan();

    // Tren jumlah pesanan: per hari (mingguan), per minggu (bulanan), per bulan (tahunan)
    String judulTren = "tahun".equals(periode) ? "Pesanan per Bulan" : "bulan".equals(periode) ? "Pesanan per Minggu" : "Pesanan per Hari";
    String[] kolom = "tahun".equals(periode) ? new String[]{"Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"}
            : "bulan".equals(periode) ? new String[]{"Mgg 1", "Mgg 2", "Mgg 3", "Mgg 4"}
            : "minggu".equals(periode) ? new String[]{"Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"} : new String[]{H.format(acuan, "d MMM")};
    int[] tren = new int[kolom.length];
    int puncak = 1;
    for (Pesanan p : lap.getDaftarPesanan()) {
        Calendar c = Calendar.getInstance();
        c.setTime(p.getWaktuDibuat());
        int i = "tahun".equals(periode) ? c.get(Calendar.MONTH)
                : "bulan".equals(periode) ? Math.min(3, (c.get(Calendar.DAY_OF_MONTH) - 1) / 7)
                : "minggu".equals(periode) ? (c.get(Calendar.DAY_OF_WEEK) + 5) % 7 : 0;
        puncak = Math.max(puncak, ++tren[i]);
    }
%>
<section class="welcome-section no-print"><div><p class="welcome-label">ANALISIS USAHA</p><h2>Laporan Laundry</h2><p>Lihat ringkasan pesanan dan pendapatan untuk membantu evaluasi operasional.</p></div>
<a class="primary-button" href="<%= ctx %>/admin/laporan/excel?periode=<%= periode %>&amp;tanggal=<%= tanggal %>">Unduh Excel</a></section>
<nav class="od-seg report-tabs no-print" aria-label="Periode laporan">
<% String[][] pilihan = {{"minggu","Minggu"},{"bulan","Bulan"},{"tahun","Tahun"}};
   for (String[] x : pilihan) { %>
    <a href="<%= ctx %>/admin/laporan?periode=<%= x[0] %>" class="<%= x[0].equals(periode) ? "active" : "" %>"><%= x[1] %></a>
<% } %>
</nav>
<h2 class="report-title">SWASH Laundry Service: Laporan <%= H.e(judul) %></h2>
<section class="stats-grid">
<article class="stat-card"><div class="stat-heading"><span>Pesanan <%= sebutan %></span></div><strong class="stat-value"><%= total %></strong><p>Jumlah pesanan</p></article>
<article class="stat-card"><div class="stat-heading"><span>Pendapatan</span></div><strong class="stat-value stat-money"><%= Ui.rpSingkat(lunas) %></strong><p>Total transaksi lunas</p></article>
<article class="stat-card"><div class="stat-heading"><span>Rata-rata Transaksi</span></div><strong class="stat-value stat-money"><%= Ui.rpSingkat(transaksi == 0 ? 0 : lunas / transaksi) %></strong><p>Per pesanan</p></article>
<article class="stat-card"><div class="stat-heading"><span>Pesanan Selesai</span></div><strong class="stat-value"><%= selesai %></strong><p>Pesanan selesai diproses</p></article>
</section>
<section class="dashboard-grid">
<article class="panel"><div class="panel-heading"><div><span class="panel-eyebrow">PERIODE</span><h3>Ringkasan</h3></div><span class="panel-period"><%= H.e(judul) %></span></div>
<div class="report-lines">
    <div><span>Jumlah pesanan masuk</span><strong><%= total %></strong></div>
    <div><span>Pesanan online / offline</span><strong><%= online %> / <%= total - batal - online %></strong></div>
    <div><span>Pesanan selesai</span><strong><%= selesai %></strong></div>
    <div><span>Pesanan dalam proses</span><strong><%= proses %></strong></div>
    <div><span>Menunggu pembayaran</span><strong><%= tungguBayar %></strong></div>
    <div><span>Pesanan dibatalkan</span><strong><%= batal %></strong></div>
    <div><span>Total berat cucian</span><strong><%= kg > 0 ? H.kg(kg) : "0 kg" %></strong></div>
    <div><span>Tagihan belum dibayar</span><strong><%= belumBayar > 0 ? H.rp(belumBayar) : "Rp0" %></strong></div>
    <div><span>Total pendapatan lunas</span><strong><%= lunas > 0 ? H.rp(lunas) : "Rp0" %></strong></div>
</div></article>
<article class="panel trend-panel"><div class="panel-heading"><div><span class="panel-eyebrow">TREN</span><h3><%= judulTren %></h3></div></div>
<div class="trend-bars">
<% for (int i = 0; i < kolom.length; i++) { %>
    <div><strong><%= tren[i] %></strong><span style="height:<%= tren[i] * 200 / puncak %>px"></span><small><%= kolom[i] %></small></div>
<% } %>
</div></article>
</section>
<section class="panel"><div class="panel-heading"><h3>Per Layanan</h3></div>
<div class="table-responsive"><table class="orders-table orders-fit"><thead><tr><th>Layanan</th><th>Pesanan</th><th>Berat</th><th>Pendapatan</th></tr></thead><tbody>
<% for (Map.Entry<String, double[]> e : layanan.entrySet()) { %><tr><td><%= H.e(e.getKey()) %></td><td><%= (int) e.getValue()[0] %></td><td><%= H.kg(e.getValue()[1]) %></td><td><%= H.rp(e.getValue()[2]) %></td></tr><% } %>
<% if (layanan.isEmpty()) { %><tr><td colspan="4">Belum ada data pada periode ini.</td></tr><% } %>
</tbody></table></div></section>
<section class="report-columns">
<article class="panel"><div class="panel-heading"><h3>Status Pesanan</h3></div><div class="report-lines">
<% for (Map.Entry<String, Integer> e : status.entrySet()) { %><div><span><%= H.e(e.getKey()) %></span><strong><%= e.getValue() %></strong></div><% } %>
<% if (status.isEmpty()) { %><p>-</p><% } %></div></article>
<article class="panel"><div class="panel-heading"><h3>Jenis Jasa</h3></div><div class="report-lines">
<% for (Map.Entry<String, Integer> e : jasa.entrySet()) { %><div><span><%= H.e(e.getKey()) %></span><strong><%= e.getValue() %></strong></div><% } %>
<% if (jasa.isEmpty()) { %><p>-</p><% } %></div></article>
<article class="panel"><div class="panel-heading"><h3>Metode Pembayaran</h3></div><div class="report-lines">
<% for (Map.Entry<String, double[]> e : metode.entrySet()) { %><div><span><%= H.e(e.getKey()) %> (<%= (int) e.getValue()[0] %>)</span><strong><%= H.rp(e.getValue()[1]) %></strong></div><% } %>
<% if (metode.isEmpty()) { %><p>-</p><% } %></div></article>
</section>
<section class="panel"><div class="panel-heading"><h3>Kinerja Driver</h3></div>
<div class="table-responsive"><table class="orders-table orders-fit"><thead><tr><th>Driver</th><th>Jemput</th><th>Antar</th><th>Selesai</th></tr></thead><tbody>
<% for (Driver d : drivers) { int jemput = 0, antar = 0, beres = 0;
       for (Tugas t : d.getDaftarTugas()) {
           if (!lap.getDaftarPesanan().contains(t.getPesanan())) continue;
           if (t instanceof TugasJemput) jemput++; else antar++;
           if ("selesai".equals(t.getStatus())) beres++;
       } %>
<tr><td><%= H.e(d.getNama()) %></td><td><%= jemput %></td><td><%= antar %></td><td><%= beres %></td></tr>
<% } %></tbody></table></div></section>
<section class="panel"><div class="panel-heading"><h3>Rincian Pesanan</h3></div>
<div class="table-responsive"><table class="orders-table orders-fit"><thead><tr><th>Tanggal</th><th>Pesanan</th><th>Pelanggan</th><th>Sumber</th><th>Layanan</th><th>Berat</th><th>Total</th><th>Bayar</th><th>Status</th></tr></thead><tbody>
<% List<Pesanan> rincian = new ArrayList<>(lap.getDaftarPesanan());
   rincian.sort((x, y) -> y.getWaktuDibuat().compareTo(x.getWaktuDibuat()));
   for (Pesanan p : rincian) { Tagihan t = p.getTagihan(); %>
<tr><td><%= H.tgl(p.getWaktuDibuat()) %></td><td class="order-id"><%= H.e(p.getKode()) %></td><td><%= H.e(p.getCustomer().getNama()) %></td><td><%= p.getSumber() %></td><td><%= H.e(p.getLayanan().getNama()) %></td><td><%= H.kg(p.getBerat()) %></td><td><%= H.rp(p.getHarga()) %></td><td><%= t != null && t.isLunas() ? "Lunas" : "Belum" %></td><td><%= Ui.labelAdmin(p) %></td></tr>
<% } %>
<% if (rincian.isEmpty()) { %><tr><td colspan="9">Belum ada pesanan pada periode ini.</td></tr><% } %>
</tbody></table></div></section>
<% if ("1".equals(request.getParameter("cetak"))) { %><script>window.addEventListener('load', function () { window.print(); });</script><% } %>
<%@ include file="/WEB-INF/views/partials/admin_footer.jspf" %>
