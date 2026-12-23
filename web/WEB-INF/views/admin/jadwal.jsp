<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Jadwal Pickup"; String menuAktif = "jadwal"; %>
<%@ include file="/WEB-INF/views/partials/admin_header.jspf" %>
<%
    List<Pesanan> daftar = (List<Pesanan>) request.getAttribute("pesananList");
    List<String[]> baris = new ArrayList<>();
    String tugaskan = "<a class=\"text-action\" href=\"" + ctx + "/admin/pesanan\">Tugaskan</a>";
    for (Pesanan p : daftar) {
        if (p.isDibatalkan()) continue;
        String alamat = p.getAlamatPickup().getAlamatLengkap();
        for (Tugas t : p.getDaftarTugas()) {
            String st = t.getStatus();
            String label = "selesai".equals(st) ? "Selesai" : "berjalan".equals(st) ? "Berjalan" : "Dijadwalkan";
            String kelas = "selesai".equals(st) ? "status-complete" : "berjalan".equals(st) ? "status-delivery" : "status-processing";
            baris.add(new String[]{H.slot(p.getJadwal().getSlot()), p.getKode(), p.getCustomer().getNama(), alamat,
                    t instanceof TugasJemput ? "Pickup" : "Antar", H.e(t.getDriver().getNama()), label, kelas});
        }
        if (p.getStatus() == StatusPesanan.MENUNGGU_PICKUP && !p.punyaTugas(TugasJemput.class)) {
            baris.add(new String[]{H.slot(p.getJadwal().getSlot()), p.getKode(), p.getCustomer().getNama(), alamat, "Pickup", tugaskan, "Menunggu", "status-waiting"});
        }
        if (p.getStatus() == StatusPesanan.DIPROSES && !p.punyaTugas(TugasAntar.class)) {
            baris.add(new String[]{H.slot(p.getJadwal().getSlot()), p.getKode(), p.getCustomer().getNama(), alamat, "Antar", tugaskan, "Menunggu", "status-waiting"});
        }
    }
    int pickupBelum = 0, antarBelum = 0, selesai = 0;
    for (String[] b : baris) {
        if ("Selesai".equals(b[6])) selesai++;
        else if ("Pickup".equals(b[4])) pickupBelum++;
        else antarBelum++;
    }
%>
<section class="welcome-section"><div><p class="welcome-label">PENJEMPUTAN &amp; PENGANTARAN</p><h2>Jadwal Pickup</h2><p>Atur jadwal pengambilan dan pengantaran pakaian pelanggan.</p></div></section>
<section class="stats-grid"><article class="stat-card"><div class="stat-heading"><span>Total Jadwal</span></div><strong class="stat-value"><%= baris.size() %></strong><p>Pickup dan pengantaran</p></article>
<article class="stat-card"><div class="stat-heading"><span>Pickup Belum Selesai</span></div><strong class="stat-value"><%= pickupBelum %></strong><p>Perlu dijemput</p></article>
<article class="stat-card"><div class="stat-heading"><span>Pengantaran Belum Selesai</span></div><strong class="stat-value"><%= antarBelum %></strong><p>Pesanan siap dikirim</p></article>
<article class="stat-card"><div class="stat-heading"><span>Selesai</span></div><strong class="stat-value"><%= selesai %></strong><p>Jadwal terselesaikan</p></article>
</section>
<section class="panel orders-panel"><div class="panel-heading orders-heading"><div><span class="panel-eyebrow">AGENDA OPERASIONAL</span><h3>Jadwal Terdekat</h3></div></div>
<div class="od-tools">
<div class="od-seg" role="group" aria-label="Filter jenis jadwal">
<button type="button" class="active" data-grup="semua">Semua</button><button type="button" data-grup="Pickup">Pickup</button><button type="button" data-grup="Antar">Antar</button>
</div>
<input type="search" class="od-search" id="odSearch" placeholder="Cari pesanan, pelanggan, atau driver" aria-label="Cari jadwal">
</div>
<div class="table-responsive"><table class="orders-table"><thead><tr><th>Waktu</th><th>ID Pesanan</th><th>Pelanggan</th><th>Alamat</th><th>Jenis</th><th>Driver</th><th>Status</th></tr></thead><tbody>
<% for (String[] b : baris) { %>
<tr data-row="<%= b[4] %>"><td><%= H.e(b[0]) %></td><td class="order-id"><%= H.e(b[1]) %></td><td><%= H.e(b[2]) %></td><td><%= H.e(b[3]) %></td><td><%= b[4] %></td><td><%= b[5] %></td><td><span class="order-status <%= b[7] %>"><%= b[6] %></span></td></tr>
<% } %></tbody></table></div>
<% if (baris.isEmpty()) { %><p class="status-hint">Belum ada jadwal.</p><% } %>
</section>
<script>
(function () {
    var grup = 'semua', cari = document.getElementById('odSearch'), tombol = document.querySelectorAll('[data-grup]');
    function saring() {
        var q = cari.value.toLowerCase();
        document.querySelectorAll('[data-row]').forEach(function (r) {
            r.hidden = (grup !== 'semua' && r.dataset.row !== grup) || r.textContent.toLowerCase().indexOf(q) < 0;
        });
    }
    tombol.forEach(function (b) { b.addEventListener('click', function () {
        grup = b.dataset.grup; tombol.forEach(function (x) { x.classList.toggle('active', x === b); }); saring();
    }); });
    cari.addEventListener('input', saring);
})();
</script>
<%@ include file="/WEB-INF/views/partials/admin_footer.jspf" %>
