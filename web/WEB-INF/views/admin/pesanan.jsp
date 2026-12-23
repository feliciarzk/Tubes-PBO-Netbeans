<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Pesanan"; String menuAktif = "pesanan"; %>
<%@ include file="/WEB-INF/views/partials/admin_header.jspf" %>
<%
    List<Pesanan> daftar = (List<Pesanan>) request.getAttribute("pesananList");
    List<Driver> drivers = (List<Driver>) request.getAttribute("driverList");
    int nTindakan = 0, nBerjalan = 0, nSelesai = 0;
    for (Pesanan p : daftar) {
        if (p.isDibatalkan()) continue;
        if (p.getStatus() == StatusPesanan.SELESAI) nSelesai++;
        else if (Ui.perluTindakan(p)) nTindakan++;
        else nBerjalan++;
    }
%>
<section class="welcome-section"><div><p class="welcome-label">MANAJEMEN PESANAN</p><h2>Semua Pesanan</h2><p>Konfirmasi pesanan baru, verifikasi berat, catat pesanan offline, dan pantau status tiap pesanan.</p></div>
<button type="button" class="primary-button" id="bukaOffline">Tambah Pesanan Offline</button></section>
<section class="stats-grid"><article class="stat-card"><div class="stat-heading"><span>Total Pesanan</span></div><strong class="stat-value"><%= daftar.size() %></strong><p>Semua pesanan tercatat</p></article>
<article class="stat-card"><div class="stat-heading"><span>Perlu Tindakan</span></div><strong class="stat-value"><%= nTindakan %></strong><p>Konfirmasi pesanan dan verifikasi</p></article>
<article class="stat-card"><div class="stat-heading"><span>Sedang Berjalan</span></div><strong class="stat-value"><%= nBerjalan %></strong><p>Pickup, bayar, proses, dan antar</p></article>
<article class="stat-card"><div class="stat-heading"><span>Selesai</span></div><strong class="stat-value"><%= nSelesai %></strong><p>Pesanan sudah diterima</p></article>
</section>
<section class="panel orders-panel"><div class="panel-heading orders-heading"><div><span class="panel-eyebrow">DAFTAR PESANAN</span><h3>Pesanan Pelanggan</h3></div>
<div class="od-actions"><button type="button" class="od-btn ghost" id="eksporCsv">Ekspor CSV</button><a class="od-btn ghost" href="<%= ctx %>/admin/laporan?periode=hari&amp;cetak=1" title="Cetak laporan hari ini">Cetak</a></div></div>
<div class="od-tools">
<div class="od-seg" role="group" aria-label="Filter status pesanan">
<button type="button" class="active" data-grup="semua">Semua <span class="od-count"><%= daftar.size() %></span></button><button type="button" data-grup="tindakan">Perlu Tindakan <span class="od-count"><%= nTindakan %></span></button><button type="button" data-grup="berjalan">Berjalan <span class="od-count"><%= nBerjalan %></span></button><button type="button" data-grup="selesai">Selesai <span class="od-count"><%= nSelesai %></span></button>
</div>
<select class="od-search od-source" id="odSumber" aria-label="Filter sumber pesanan"><option value="semua">Semua sumber</option><option value="Online">Online</option><option value="Offline">Offline</option></select>
<input type="search" class="od-search" id="odSearch" placeholder="Cari ID pesanan, pelanggan, atau layanan" aria-label="Cari pesanan">
</div>
<div class="table-responsive"><table class="orders-table orders-fit"><thead><tr><th>ID Pesanan</th><th>Pelanggan</th><th>Layanan</th><th>Tanggal</th><th>Total</th><th>Status</th><th>Aksi</th></tr></thead><tbody>
<% List<Pesanan> urut = new ArrayList<>(daftar);
   urut.sort((x, y) -> y.getWaktuDibuat().compareTo(x.getWaktuDibuat()));
   for (Pesanan p : urut) {
    String grup = p.isDibatalkan() ? "batal" : p.getStatus() == StatusPesanan.SELESAI ? "selesai" : Ui.perluTindakan(p) ? "tindakan" : "berjalan";
    String kode = H.e(p.getKode());
    Tagihan t = p.getTagihan();
%>
<tr data-row="<%= grup %>" data-asal="<%= p.getSumber() %>" data-kode="<%= kode %>">
    <td class="order-id" data-csv><%= kode %></td>
    <td class="cell-wrap" data-csv><%= H.e(p.getCustomer().getNama()) %><small class="od-type"><%= p.isOffline() ? "Offline · " : "" %><%= Ui.jenis(p) %></small></td>
    <td class="cell-wrap" data-csv><%= H.e(p.getLayanan().getNama()) %></td>
    <td data-csv><%= H.format(p.getWaktuDibuat(), "dd MMM yyyy") %></td>
    <td data-csv><%= H.rp(p.getHarga()) %></td>
    <td class="cell-wrap" data-csv><span class="order-status <%= Ui.kelasAdmin(p) %>"><%= Ui.labelAdmin(p) %></span></td>
    <td>
        <div class="od-actions od-nowrap">
        <% if (p.perluKonfirmasi()) { %>
            <button type="button" class="od-btn" data-open="acc">ACC &amp; Atur Jam</button>
        <% } else if (!p.isDibatalkan() && p.getStatus() == StatusPesanan.MENUNGGU_KONFIRMASI) { %>
            <button type="button" class="od-btn" data-open="berat">Verifikasi Berat</button>
        <% } else if (Ui.butuhAntar(p)) { %>
            <button type="button" class="od-btn" data-open="antar">Kirim Antar</button>
        <% } else if (!p.isDibatalkan() && p.isOffline() && p.getStatus() == StatusPesanan.MENUNGGU_PEMBAYARAN) { %>
            <form method="post" action="<%= ctx %>/admin/pesanan/lunas"><input type="hidden" name="kode" value="<%= kode %>"><button class="od-btn" type="submit">Terima Pembayaran</button></form>
        <% } else if (!p.isDibatalkan() && Pesanan.AMBIL_SENDIRI.equals(p.getTipeAntar()) && p.getStatus() == StatusPesanan.DIPROSES) { %>
            <form method="post" action="<%= ctx %>/admin/pesanan/serahkan"><input type="hidden" name="kode" value="<%= kode %>"><button class="od-btn" type="submit">Sudah Diambil</button></form>
        <% } %>
            <button type="button" class="od-btn ghost" data-open="detail">Detail</button>
        </div>
        <template data-isi="detail">
            <h3>Detail <%= kode %></h3>
            <dl class="od-detail">
                <dt>Pelanggan</dt><dd><%= H.e(p.getCustomer().getNama()) %></dd>
                <dt>No. HP</dt><dd><%= p.getCustomer().getPhone() == null || p.getCustomer().getPhone().isEmpty() ? "-" : H.e(p.getCustomer().getPhone()) %></dd>
                <dt>Sumber</dt><dd><%= p.getSumber() %></dd>
                <dt>Layanan</dt><dd><%= H.e(p.getLayanan().getNama()) %></dd>
                <dt>Jenis</dt><dd><%= Ui.jenis(p) %></dd>
                <dt>Alamat</dt><dd><%= H.e(p.getAlamatPickup().getAlamatLengkap()) %></dd>
                <dt>Jadwal</dt><dd><%= H.format(p.getJadwal().getTanggal(), "dd MMM yyyy") %>, <%= H.slot(p.getJadwal().getSlot()) %></dd>
                <dt>Berat</dt><dd><%= H.kg(p.getBerat()) %></dd>
                <dt>Total</dt><dd><%= H.rp(p.getHarga()) %></dd>
                <dt>Pembayaran</dt><dd><%= t == null ? "-" : t.isLunas() ? "Lunas · " + H.e(t.getMetode()) : "Belum lunas" %></dd>
                <% for (Tugas tg : p.getDaftarTugas()) { %><dt>Driver <%= tg.getJenis().toLowerCase() %></dt><dd><%= H.e(tg.getDriver().getNama()) %> (<%= H.e(tg.getStatus()) %>)</dd><% } %>
                <dt>Status</dt><dd><%= Ui.labelAdmin(p) %></dd>
            </dl>
            <div class="od-foot"><button type="button" class="od-btn ghost lg" data-tutup>Tutup</button></div>
        </template>
        <% if (p.perluKonfirmasi()) { %>
        <template data-isi="acc">
            <form method="post" action="<%= ctx %>/admin/pesanan/acc">
                <h3>ACC &amp; Atur Jam <%= kode %></h3>
                <p class="od-sub"><%= H.e(p.getCustomer().getNama()) %> · <%= H.format(p.getJadwal().getTanggal(), "dd MMM yyyy") %></p>
                <input type="hidden" name="kode" value="<%= kode %>">
                <div class="od-field od-space-top"><label for="slot-<%= kode %>">Jam penjemputan</label><select id="slot-<%= kode %>" name="slot"><% for (String s : pesanan.JadwalPickup.SLOT) { %><option value="<%= s %>" <%= s.equals(p.getJadwal().getSlot()) ? "selected" : "" %>><%= H.slot(s) %></option><% } %></select></div>
                <div class="od-foot"><button type="button" class="od-btn ghost lg" data-tutup>Batal</button><button type="submit" class="od-btn lg">ACC Pesanan</button></div>
            </form>
        </template>
        <% } else if (p.getStatus() == StatusPesanan.MENUNGGU_KONFIRMASI) { %>
        <template data-isi="berat">
            <form method="post" action="<%= ctx %>/admin/pesanan/konfirmasi">
                <h3>Verifikasi Berat <%= kode %></h3>
                <p class="od-sub">Berat diisi driver. Setelah diverifikasi, tagihan dikirim ke pelanggan.</p>
                <input type="hidden" name="kode" value="<%= kode %>">
                <dl class="od-detail"><dt>Layanan</dt><dd><%= H.e(p.getLayanan().getNama()) %></dd><dt>Berat</dt><dd><%= H.kg(p.getBerat()) %></dd><dt>Total tagihan</dt><dd><%= H.rp(p.getHarga()) %></dd></dl>
                <div class="od-foot"><button type="button" class="od-btn ghost lg" data-tutup>Batal</button><button type="submit" class="od-btn lg">Verifikasi</button></div>
            </form>
        </template>
        <% } else if (Ui.butuhAntar(p)) { %>
        <template data-isi="antar">
            <form method="post" action="<%= ctx %>/admin/pesanan/tugaskan">
                <h3>Kirim Antar <%= kode %></h3>
                <p class="od-sub"><%= H.e(p.getCustomer().getNama()) %> · <%= H.e(p.getAlamatPickup().getAlamatLengkap()) %></p>
                <input type="hidden" name="kode" value="<%= kode %>">
                <div class="od-field od-space-top"><label for="driver-<%= kode %>">Driver</label><select id="driver-<%= kode %>" name="driver" required><option value="">Pilih driver</option><% for (Driver dr : drivers) { %><option value="<%= H.e(dr.getKode()) %>"><%= H.e(dr.getNama()) %></option><% } %></select></div>
                <div class="od-foot"><button type="button" class="od-btn ghost lg" data-tutup>Batal</button><button type="submit" class="od-btn lg">Tugaskan</button></div>
            </form>
        </template>
        <% } %>
    </td>
</tr>
<% } %></tbody></table></div>
</section>
<div class="od-modal" id="modalAksi" role="dialog" aria-modal="true"><div class="od-dialog"></div></div>
<div class="od-modal" id="modalOffline" role="dialog" aria-modal="true" aria-labelledby="off-judul">
<form method="post" action="<%= ctx %>/admin/pesanan/offline" class="od-dialog">
    <h3 id="off-judul">Tambah Pesanan Offline</h3>
    <p class="od-sub">Untuk pelanggan yang datang langsung ke toko.</p>
    <div class="od-row2 od-space-top">
        <div class="od-field"><label for="off-nama">Nama pelanggan</label><input id="off-nama" name="nama" required></div>
        <div class="od-field"><label for="off-phone">No. HP (opsional)</label><input id="off-phone" name="phone" inputmode="tel"></div>
    </div>
    <div class="od-row2">
        <div class="od-field"><label for="off-layanan">Layanan</label><select id="off-layanan" name="layanan"><% for (Layanan l : (List<Layanan>) request.getAttribute("layananList")) { %><option value="<%= H.e(l.getKode()) %>"><%= H.e(l.getNama()) %> (<%= H.rp(l.getHargaPerKg()) %>/kg)</option><% } %></select></div>
        <div class="od-field"><label for="off-berat">Berat (kg)</label><input id="off-berat" name="berat" type="number" min="0.1" step="0.1" required></div>
    </div>
    <div class="od-row2">
        <div class="od-field"><label for="off-tipe">Pengambilan</label><select id="off-tipe" name="tipeAntar"><option value="<%= Pesanan.AMBIL_SENDIRI %>">Ambil di toko</option><option value="<%= Pesanan.ANTAR_SAJA %>">Diantar driver</option></select></div>
        <div class="od-field"><label for="off-metode">Pembayaran</label><select id="off-metode" name="metode"><option value="qris">Lunas, QRIS</option><option value="nanti">Belum dibayar</option></select></div>
    </div>
    <div class="od-row2" id="off-alamat">
        <div class="od-field"><label for="off-jalan">Jalan</label><input id="off-jalan" name="jalan"></div>
        <div class="od-field"><label for="off-kota">Kota</label><input id="off-kota" name="kota" value="Surabaya"></div>
    </div>
    <div class="od-foot"><button type="button" class="od-btn ghost lg" data-tutup>Batal</button><button type="submit" class="od-btn lg">Simpan pesanan</button></div>
</form>
</div>
<script>
(function () {
    var grup = 'semua', sumber = document.getElementById('odSumber'), cari = document.getElementById('odSearch'), tombol = document.querySelectorAll('[data-grup]');
    function saring() {
        var q = cari.value.toLowerCase();
        document.querySelectorAll('tr[data-row]').forEach(function (r) {
            var teks = Array.prototype.map.call(r.querySelectorAll('[data-csv]'), function (c) { return c.textContent; }).join(' ').toLowerCase();
            r.hidden = (grup !== 'semua' && r.dataset.row !== grup) || (sumber.value !== 'semua' && r.dataset.asal !== sumber.value) || teks.indexOf(q) < 0;
        });
    }
    tombol.forEach(function (b) { b.addEventListener('click', function () {
        grup = b.dataset.grup; tombol.forEach(function (x) { x.classList.toggle('active', x === b); }); saring();
    }); });
    sumber.addEventListener('change', saring);
    cari.addEventListener('input', saring);

    // CSV berisi baris yang sedang tampil; awalan = + - @ dinetralkan supaya tidak jadi rumus di Excel
    document.getElementById('eksporCsv').addEventListener('click', function () {
        function sel(teks) {
            teks = teks.replace(/\s+/g, ' ').trim();
            if (/^[=+\-@]/.test(teks) && teks !== '-') teks = "'" + teks;
            return '"' + teks.replace(/"/g, '""') + '"';
        }
        var baris = ['ID Pesanan,Pelanggan,Layanan,Tanggal,Total,Status'];
        document.querySelectorAll('tr[data-row]').forEach(function (r) {
            if (!r.hidden) baris.push(Array.prototype.map.call(r.querySelectorAll('[data-csv]'), function (c) { return sel(c.textContent); }).join(','));
        });
        var a = document.createElement('a');
        a.href = URL.createObjectURL(new Blob(['\ufeff' + baris.join('\r\n')], { type: 'text/csv;charset=utf-8' }));
        a.download = 'pesanan-swash.csv';
        document.body.appendChild(a); a.click(); a.remove();
    });

    var aksi = document.getElementById('modalAksi'), isi = aksi.firstElementChild;
    var modal = document.getElementById('modalOffline'), tipe = document.getElementById('off-tipe'), alamat = document.getElementById('off-alamat');
    function tutup() { modal.classList.remove('open'); aksi.classList.remove('open'); }
    function buka(baris, jenis) {
        var t = baris.querySelector('template[data-isi="' + jenis + '"]');
        if (!t) return;
        isi.innerHTML = '';
        isi.appendChild(t.content.cloneNode(true));
        aksi.classList.add('open');
    }
    document.querySelectorAll('[data-open]').forEach(function (b) { b.addEventListener('click', function () { buka(b.closest('tr'), b.dataset.open); }); });
    function aturAlamat() {
        var antar = tipe.value === 'Antar Saja';
        alamat.hidden = !antar;
        alamat.querySelectorAll('input').forEach(function (i) { i.required = antar; });
    }
    document.getElementById('bukaOffline').addEventListener('click', function () { modal.classList.add('open'); document.getElementById('off-nama').focus(); });
    [modal, aksi].forEach(function (m) { m.addEventListener('click', function (e) { if (e.target === m || e.target.hasAttribute('data-tutup')) tutup(); }); });
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') tutup(); });
    tipe.addEventListener('change', aturAlamat);
    aturAlamat();

    // datang dari dashboard: langsung buka aksi pesanan yang dipilih
    var minta = new URLSearchParams(location.search).get('aksi');
    document.querySelectorAll('tr[data-kode]').forEach(function (r) {
        if (r.dataset.kode === minta) { var b = r.querySelector('[data-open]'); if (b) buka(r, b.dataset.open); }
    });
})();
</script>
<%@ include file="/WEB-INF/views/partials/admin_footer.jspf" %>
