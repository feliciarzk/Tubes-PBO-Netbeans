<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Manajemen Shift"; String menuAktif = "shift"; %>
<%@ include file="/WEB-INF/views/partials/admin_header.jspf" %>
<%
    Date waktuBuka = (Date) request.getAttribute("jamBuka");
    Date waktuTutup = (Date) request.getAttribute("jamTutup");
    String dibukaOleh = (String) request.getAttribute("dibukaOleh");
    List<Pesanan> daftar = (List<Pesanan>) request.getAttribute("pesananList");

    String kunci = new java.text.SimpleDateFormat("yyyyMMdd").format(new Date());
    java.text.SimpleDateFormat fmtKunci = new java.text.SimpleDateFormat("yyyyMMdd");
    List<Pesanan> hariIni = new ArrayList<>();
    int total = 0, selesai = 0;
    double pendapatan = 0;
    for (Pesanan p : daftar) {
        if (p.isDibatalkan()) continue;
        Tagihan t = p.getTagihan();
        if (t != null && t.isLunas() && kunci.equals(fmtKunci.format(t.getWaktuBayar()))) pendapatan += t.getTotal();
        if (!kunci.equals(fmtKunci.format(p.getWaktuDibuat()))) continue;
        hariIni.add(p);
        total++;
        if (p.getStatus() == StatusPesanan.SELESAI) selesai++;
    }
    java.text.SimpleDateFormat fmtHari = new java.text.SimpleDateFormat("EEEE, dd MMMM yyyy", new Locale("id", "ID"));
    java.text.SimpleDateFormat fmtJam = new java.text.SimpleDateFormat("HH.mm");
    String tanggalHariIni = fmtHari.format(new Date());
    String jamBuka = waktuBuka == null ? "-" : fmtJam.format(waktuBuka);
    String jamTutup = waktuTutup == null ? "-" : fmtJam.format(waktuTutup);

    boolean buka = waktuBuka != null && waktuTutup == null, tutup = waktuTutup != null, belum = waktuBuka == null;
    String petunjuk = belum ? "Tekan \"Buka Toko\" untuk memulai shift hari ini."
            : buka ? "Tekan \"Tutup Toko\" setelah semua pekerjaan hari ini selesai."
            : "Shift hari ini selesai. Laporan harian siap dicetak.";
%>
<section class="welcome-section no-print"><div><p class="welcome-label">SHIFT HARI INI</p><h2>Buka &amp; Tutup Toko</h2><p><%= H.e(tanggalHariIni) %>. Catat jam buka dan tutup, lalu cetak laporan harian setelah toko ditutup.</p></div></section>

<section class="panel no-print">
    <div class="panel-heading"><div><span class="panel-eyebrow">STATUS TOKO</span><h3>Kontrol Shift</h3></div>
        <span class="shift-badge <%= buka ? "open" : tutup ? "closed" : "" %>"><%= belum ? "Belum dibuka" : buka ? "Toko buka" : "Toko tutup" %></span></div>
    <div class="shift-controls">
        <form method="post" action="<%= ctx %>/admin/shift/buka"><button type="submit" class="shift-btn" <%= belum ? "" : "disabled" %>>Buka Toko</button></form>
        <form method="post" action="<%= ctx %>/admin/shift/tutup" onsubmit="return confirm('Tutup toko sekarang?');"><button type="submit" class="shift-btn" <%= buka ? "" : "disabled" %>>Tutup Toko</button></form>
        <button type="button" class="shift-btn" onclick="window.print()" <%= tutup ? "" : "disabled" %>>Cetak Laporan Harian</button>
    </div>
    <p class="shift-hint"><%= petunjuk %><%= dibukaOleh == null ? "" : " Dibuka oleh " + H.e(dibukaOleh) + "." %></p>
</section>

<h2 class="report-title">SWASH Laundry Service: Laporan Harian <%= H.e(tanggalHariIni) %></h2>
<section class="panel orders-panel">
    <div class="panel-heading"><div><span class="panel-eyebrow"><%= H.e(tanggalHariIni.toUpperCase()) %></span><h3>Laporan Harian</h3></div></div>
    <div class="report-meta shift-meta">
        <div><small>Jam Buka</small><strong><%= jamBuka %></strong></div>
        <div><small>Jam Tutup</small><strong><%= jamTutup %></strong></div>
        <div><small>Total Pesanan</small><strong><%= total %></strong></div>
        <div><small>Selesai</small><strong><%= selesai %></strong></div>
        <div><small>Belum Selesai</small><strong><%= total - selesai %></strong></div>
        <div><small>Pendapatan Lunas</small><strong><%= pendapatan > 0 ? H.rp(pendapatan) : "Rp0" %></strong></div>
    </div>
    <div class="table-responsive">
        <table class="orders-table orders-fit">
            <thead><tr><th>ID Pesanan</th><th>Pelanggan</th><th>Layanan</th><th>Total</th><th>Status</th></tr></thead>
            <tbody>
            <% if (hariIni.isEmpty()) { %>
                <tr><td colspan="5">Belum ada pesanan hari ini.</td></tr>
            <% } for (Pesanan p : hariIni) { %>
                <tr><td class="order-id"><%= H.e(p.getKode()) %></td><td><%= H.e(p.getCustomer().getNama()) %></td><td><%= H.e(p.getLayanan().getNama()) %></td><td><%= H.rp(p.getHarga()) %></td><td><%= Ui.labelAdmin(p) %></td></tr>
            <% } %>
            </tbody>
        </table>
    </div>
</section>
<%@ include file="/WEB-INF/views/partials/admin_footer.jspf" %>
