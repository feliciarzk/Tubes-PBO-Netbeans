<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Profil"; String menuAktif = "profil"; %>
<%@ include file="/WEB-INF/views/partials/admin_header.jspf" %>
<section class="welcome-section"><div><p class="welcome-label">PENGATURAN AKUN</p><h2>Profil Administrator</h2><p>Kelola informasi pribadi dan keamanan akun administrator SWASH.</p></div></section>
<div class="profile-page">
<section class="profile-card">
    <div class="profile-heading"><div class="profile-avatar-large">A</div><div><h3>Admin</h3><p>Administrator · Shift <%= H.e(me.getShift()) %></p></div></div>
    <h3 class="profile-section-title">Informasi Pribadi</h3>
    <form method="post" action="<%= ctx %>/profil" class="profile-form"><input type="hidden" name="aksi" value="profil">
        <div class="form-group"><label for="nama">Nama Lengkap</label><input id="nama" name="nama" value="<%= H.e(me.getNama()) %>" required></div>
        <div class="form-group"><label for="email">Email</label><input id="email" value="<%= H.e(me.getEmail()) %>" readonly></div>
        <div class="form-group"><label for="phone">Nomor HP</label><input id="phone" name="phone" value="<%= H.e(me.getPhone()) %>"></div>
        <div class="form-group"><label for="kode">Kode Admin</label><input id="kode" value="<%= H.e(me.getKode()) %>" readonly><small>Kode admin tidak dapat diubah.</small></div>
        <button type="submit" class="btn-save">Simpan Perubahan</button></form>
</section>
<section class="profile-card">
    <h3 class="profile-section-title">Keamanan Akun</h3>
    <p class="profile-note">Perbarui password secara berkala untuk menjaga keamanan akun.</p>
    <form method="post" action="<%= ctx %>/profil" class="profile-form"><input type="hidden" name="aksi" value="password">
        <div class="form-group"><label for="lama">Password Lama</label><input id="lama" type="password" name="lama" placeholder="Masukkan password lama" required></div>
        <div class="form-group"><label for="baru">Password Baru</label><input id="baru" type="password" name="baru" minlength="6" placeholder="Masukkan password baru" required></div>
        <div class="form-group"><label for="konfirmasi">Konfirmasi Password Baru</label><input id="konfirmasi" type="password" name="konfirmasi" minlength="6" placeholder="Ulangi password baru" required></div>
        <button type="submit" class="btn-save">Ganti Password</button></form>
    <h3 class="profile-section-title">Sesi Akun</h3>
    <div class="profile-form"><a href="<%= ctx %>/logout" class="btn-save">Keluar</a></div>
</section>
</div>
<%@ include file="/WEB-INF/views/partials/admin_footer.jspf" %>
