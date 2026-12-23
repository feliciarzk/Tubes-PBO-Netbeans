<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Profil"; String menuAktif = "profil"; %>
<%@ include file="/WEB-INF/views/partials/customer_header.jspf" %>
<% profil.Alamat al = me.getAlamatProfil(); %>
<header class="admin-topbar"><h1>Profil</h1></header>
<section class="welcome-section"><div><p class="welcome-label">PENGATURAN AKUN</p><h2>Profil Saya</h2><p>Kelola data akun dan keamanan.</p></div></section>
<div class="profile-page">
<div class="profile-stack">
<section class="profile-card">
    <div class="profile-heading"><div class="profile-avatar-large">P</div><div><h3>Pelanggan</h3><p>Pelanggan SWASH</p></div></div>
    <h3 class="profile-section-title">Informasi Pribadi</h3>
    <form method="post" action="<%= ctx %>/profil" class="profile-form">
        <input type="hidden" name="aksi" value="profil">
        <div class="form-group"><label for="nama">Nama Lengkap</label><input id="nama" name="nama" value="<%= H.e(me.getNama()) %>" required></div>
        <div class="form-group"><label for="email">Email</label><input id="email" value="<%= H.e(me.getEmail()) %>" readonly></div>
        <div class="form-group"><label for="phone">Nomor HP</label><input id="phone" name="phone" value="<%= H.e(me.getPhone()) %>"></div>
        <div class="form-group"><label for="kode">Kode Pelanggan</label><input id="kode" value="<%= H.e(me.getKode()) %>" readonly><small>Kode pelanggan tidak dapat diubah.</small></div>
        <button type="submit" class="btn-save">Simpan Perubahan</button>
    </form>
</section>
<section class="profile-card">
    <h3 class="profile-section-title">Alamat Utama</h3>
    <form method="post" action="<%= ctx %>/profil" class="profile-form">
        <input type="hidden" name="aksi" value="alamat">
        <div class="form-group"><label for="jalan">Jalan</label><input id="jalan" name="jalan" value="<%= al == null ? "" : H.e(al.getJalan()) %>" required></div>
        <div class="form-group"><label for="kota">Kota</label><input id="kota" name="kota" value="<%= al == null ? "" : H.e(al.getKota()) %>" required></div>
        <button type="submit" class="btn-save">Simpan Alamat</button>
    </form>
</section>
</div>
<section class="profile-card">
    <h3 class="profile-section-title">Keamanan Akun</h3>
    <p class="profile-note">Perbarui password secara berkala untuk menjaga keamanan akun.</p>
    <form method="post" action="<%= ctx %>/profil" class="profile-form">
        <input type="hidden" name="aksi" value="password">
        <div class="form-group"><label for="lama">Password Lama</label><input id="lama" type="password" name="lama" placeholder="Masukkan password lama" required></div>
        <div class="form-group"><label for="baru">Password Baru</label><input id="baru" type="password" name="baru" minlength="6" placeholder="Masukkan password baru" required></div>
        <div class="form-group"><label for="konfirmasi">Konfirmasi Password Baru</label><input id="konfirmasi" type="password" name="konfirmasi" minlength="6" placeholder="Ulangi password baru" required></div>
        <button type="submit" class="btn-save">Ganti Password</button>
    </form>
</section>
<section class="profile-card danger-card">
    <h3 class="profile-section-title">Hapus Akun</h3>
    <p class="profile-note">Akun yang dihapus tidak bisa dipakai masuk lagi. Akun tidak bisa dihapus selama masih ada pesanan berjalan.</p>
    <form method="post" action="<%= ctx %>/profil" class="profile-form" onsubmit="return confirm('Hapus akun secara permanen?');">
        <input type="hidden" name="aksi" value="hapus">
        <div class="form-group"><label for="hapus-password">Masukkan password untuk konfirmasi</label><input id="hapus-password" type="password" name="password" required></div>
        <button type="submit" class="btn-danger">Hapus Akun</button>
    </form>
</section>
</div>
<%@ include file="/WEB-INF/views/partials/customer_footer.jspf" %>
