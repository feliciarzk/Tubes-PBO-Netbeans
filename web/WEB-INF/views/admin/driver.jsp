<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Driver"; String menuAktif = "driver"; %>
<%@ include file="/WEB-INF/views/partials/admin_header.jspf" %>
<%
    List<Driver> drivers = (List<Driver>) request.getAttribute("driverList");
    List<Pesanan> daftar = (List<Pesanan>) request.getAttribute("pesananList");
    List<Pesanan> perluDriver = new ArrayList<>();
    List<Pesanan> pickup = new ArrayList<>();
    List<Tugas> menunggu = new ArrayList<>();
    List<String> penanda = new ArrayList<>();
    for (Pesanan p : daftar) {
        if (p.isDibatalkan()) continue;
        if (!p.isOffline() && p.getStatus() == StatusPesanan.MENUNGGU_PICKUP) pickup.add(p);
        if (Ui.butuhJemput(p) || Ui.butuhAntar(p)) perluDriver.add(p);
        for (Tugas t : p.getDaftarTugas()) {
            if ("ditugaskan".equals(t.getStatus())) menunggu.add(t);
        }
        Tugas jalan = Ui.tugasJalan(p);
        if (jalan != null) penanda.add(Ui.titik(Ui.lokasiAlamat(p.getAlamatPickup().getAlamatLengkap()), "dest", jalan.getJenis() + " " + p.getKode()));
    }
    int bertugas = 0;
    for (Driver d : drivers) {
        if (d.punyaTugasAktif()) bertugas++;
        if (d.getLokasi() != null) penanda.add(Ui.titik(d.getLokasi(), "driver", d.getNama()));
    }
%>
<section class="welcome-section"><div><p class="welcome-label">OPERASIONAL</p><h2>Pantau dan tugaskan driver</h2><p>Kelola akun driver, lihat posisinya, dan bagikan tugas.</p></div></section>
<section class="stats-grid">
<article class="stat-card"><div class="stat-heading"><span>Total Driver</span></div><strong class="stat-value"><%= drivers.size() %></strong><p>Driver terdaftar</p></article>
<article class="stat-card"><div class="stat-heading"><span>Sedang Bertugas</span></div><strong class="stat-value"><%= bertugas %></strong><p>Punya tugas aktif</p></article>
<article class="stat-card"><div class="stat-heading"><span>Tersedia</span></div><strong class="stat-value"><%= drivers.size() - bertugas %></strong><p>Siap menerima tugas</p></article>
<article class="stat-card"><div class="stat-heading"><span>Menunggu Driver</span></div><strong class="stat-value"><%= perluDriver.size() %></strong><p>Belum ditugaskan</p></article>
</section>

<section class="panel"><div class="panel-heading"><div><span class="panel-eyebrow">AKUN DRIVER</span><h3>Kelola driver</h3></div><span class="driver-count"><%= drivers.size() %> terdaftar</span></div>
    <form class="drv-add" method="post" action="<%= ctx %>/admin/driver/tambah">
        <div class="drv-add-title"><strong>Tambah driver baru</strong><small>Kode driver dibuat otomatis. Password minimal 8 karakter.</small></div>
        <input class="od-search span2" name="nama" placeholder="Nama lengkap" aria-label="Nama lengkap" required>
        <input class="od-search span2" name="email" type="email" placeholder="Email login" aria-label="Email login" required>
        <input class="od-search span2" name="password" type="password" placeholder="Password" aria-label="Password" minlength="8" required>
        <input class="od-search span2" name="phone" inputmode="tel" placeholder="No. HP (opsional)" aria-label="No. HP">
        <input class="od-search span2" name="kendaraan" placeholder="Kendaraan (opsional)" aria-label="Kendaraan">
        <input class="od-search span2" name="plat" placeholder="Plat nomor (opsional)" aria-label="Plat nomor">
        <button type="submit" class="od-btn lg">Tambah</button>
    </form>
    <% for (Driver d : drivers) { String k = H.e(d.getKode()); %>
    <details class="drv-edit">
        <summary><strong><%= H.e(d.getNama()) %></strong><small><%= k %> · <%= H.e(d.getEmail()) %> · <%= H.e(d.getKendaraan()) %> <%= H.e(d.getPlat()) %></small></summary>
        <form class="drv-add" method="post" action="<%= ctx %>/admin/driver/ubah" id="ubah-<%= k %>">
            <input type="hidden" name="kode" value="<%= k %>">
            <input class="od-search span2" name="nama" value="<%= H.e(d.getNama()) %>" aria-label="Nama" required>
            <input class="od-search span2" name="phone" placeholder="No. HP" value="<%= "-".equals(d.getPhone()) ? "" : H.e(d.getPhone()) %>" aria-label="No. HP">
            <input class="od-search span2" name="kendaraan" placeholder="Kendaraan" value="<%= "-".equals(d.getKendaraan()) ? "" : H.e(d.getKendaraan()) %>" aria-label="Kendaraan">
            <input class="od-search span2" name="plat" placeholder="Plat nomor" value="<%= "-".equals(d.getPlat()) ? "" : H.e(d.getPlat()) %>" aria-label="Plat nomor">
        </form>
        <div class="od-actions drv-edit-actions">
            <button type="submit" class="od-btn" form="ubah-<%= k %>">Simpan</button>
            <form method="post" action="<%= ctx %>/admin/driver/hapus" onsubmit="return confirm('Hapus driver ini?');"><input type="hidden" name="kode" value="<%= k %>"><button type="submit" class="od-btn danger">Hapus</button></form>
        </div>
    </details>
    <% } %>
</section>

<section class="drv-grid">
<article class="panel"><div class="panel-heading"><div><span class="panel-eyebrow">PETA</span><h3>Posisi Driver</h3></div></div>
    <div class="drv-map" data-map="<%= H.e("[" + String.join(",", penanda) + "]") %>"></div>
    <p class="demo-note"><span class="legend-dot driver"></span>Driver &nbsp; <span class="legend-dot dest"></span>Tujuan yang sedang dikerjakan. Titik alamat masih perkiraan.</p>
</article>
<article class="panel"><div class="panel-heading"><div><span class="panel-eyebrow">DRIVER</span><h3>Status Driver</h3></div></div>
    <div class="drv-list">
    <% for (Driver d : drivers) { %>
        <div class="drv-item"><span class="drv-avatar"><%= H.e(Ui.inisial(d.getNama())) %></span>
            <div class="drv-info"><strong><%= H.e(d.getNama()) %></strong><small><%= H.e(d.getKendaraan()) %> · <%= H.e(d.getPlat()) %></small></div>
            <span class="st-chip <%= d.punyaTugasAktif() ? "st-busy" : "st-free" %>"><%= d.punyaTugasAktif() ? "Bertugas" : "Tersedia" %></span></div>
    <% } %>
    </div>
</article>
</section>

<section class="panel"><div class="panel-heading"><div><span class="panel-eyebrow">PENUGASAN</span><h3>Tugaskan driver ke pesanan</h3></div><span class="driver-count"><%= perluDriver.size() %> menunggu driver</span></div>
<% if (perluDriver.isEmpty()) { %><p class="od-empty">Semua pesanan sudah punya driver.</p><% } %>
<% for (Pesanan p : perluDriver) { boolean jemput = Ui.butuhJemput(p); %>
    <form class="assign-card" method="post" action="<%= ctx %>/admin/pesanan/tugaskan">
        <input type="hidden" name="kode" value="<%= H.e(p.getKode()) %>"><input type="hidden" name="kembali" value="driver">
        <div class="assign-info"><strong><%= H.e(p.getKode()) %> · <%= H.e(p.getCustomer().getNama()) %></strong><small><%= jemput ? "Jemput pukul " + p.getJadwal().getSlot().split("-")[0] : "Antar" %> · <%= H.e(p.getAlamatPickup().getAlamatLengkap()) %></small></div>
        <select class="assign-select" name="driver" required aria-label="Pilih driver"><option value="">Pilih driver</option><% for (Driver d : drivers) { %><option value="<%= H.e(d.getKode()) %>"><%= H.e(d.getNama()) %><%= d.punyaTugasAktif() ? " (bertugas)" : "" %></option><% } %></select>
        <button class="assign-btn" type="submit">Tugaskan</button>
    </form>
<% } %>
    <h4 class="sub-title">MENUNGGU KONFIRMASI DRIVER</h4>
<% if (menunggu.isEmpty()) { %><p class="od-empty">Tidak ada tugas yang menunggu konfirmasi.</p><% } %>
<% for (Tugas t : menunggu) { %>
    <div class="pending-row"><div class="assign-info"><strong><%= H.e(t.getPesanan().getKode()) %> · <%= H.e(t.getPesanan().getCustomer().getNama()) %></strong><small><%= t.getJenis() %>, ditugaskan ke <%= H.e(t.getDriver().getNama()) %> · <%= Ui.selisih(t.getDibuat()) %> lalu</small></div><span class="st-chip st-wait">Menunggu driver</span></div>
<% } %>
</section>

<section class="panel orders-panel"><div class="panel-heading"><div><span class="panel-eyebrow">PENJEMPUTAN</span><h3>Daftar Pickup</h3></div><span class="driver-count"><%= pickup.size() %> pickup</span></div>
<% if (pickup.isEmpty()) { %><p class="od-empty">Tidak ada pickup yang menunggu.</p><% } else { %>
<div class="table-responsive"><table class="orders-table orders-fit"><thead><tr><th>Tanggal</th><th>Jam</th><th>Pesanan</th><th>Pelanggan</th><th>Alamat</th><th>Driver</th></tr></thead><tbody>
<% for (Pesanan p : pickup) { %>
<tr><td><%= H.format(p.getJadwal().getTanggal(), "dd MMM yyyy") %></td><td><%= H.slot(p.getJadwal().getSlot()) %></td><td class="order-id"><%= H.e(p.getKode()) %></td><td><%= H.e(p.getCustomer().getNama()) %></td><td class="cell-wrap"><%= H.e(p.getAlamatPickup().getAlamatLengkap()) %></td>
<td><% if (p.perluKonfirmasi()) { %><a class="order-status status-waiting" href="<%= ctx %>/admin/pesanan?aksi=<%= H.e(p.getKode()) %>">Perlu konfirmasi</a><% } else if (p.getDaftarTugas().isEmpty()) { %><span class="order-status status-waiting">Belum ditugaskan</span><% } else { %><%= H.e(p.getDaftarTugas().get(0).getDriver().getNama()) %><% } %></td></tr>
<% } %></tbody></table></div>
<% } %>
</section>
<%@ include file="/WEB-INF/views/partials/leaflet.jspf" %>
<%@ include file="/WEB-INF/views/partials/admin_footer.jspf" %>
