<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Pengaturan"; String menuAktif = "pengaturan"; %>
<%@ include file="/WEB-INF/views/partials/driver_header.jspf" %>
<h1 class="page-title">Pengaturan</h1>
<p class="page-sub">Tersimpan di HP ini.</p>
<article class="task-card">
    <h2 class="card-title">Lokasi</h2>
    <label class="switch-row">
        <span class="switch-text"><strong>Bagikan lokasi ke admin</strong><small data-track-status data-state="searching">Mencari lokasi...</small></span>
        <input type="checkbox" class="switch" data-setting="share">
    </label>
    <details class="more">
        <summary>Lanjutan</summary>
        <p class="note">Lokasi hanya terkirim selama halaman aplikasi terbuka. Butuh izin lokasi dari browser, serta koneksi HTTPS atau localhost.</p>
    </details>
</article>
<article class="task-card">
    <h2 class="card-title">Peta</h2>
    <label class="switch-row">
        <span class="switch-text"><strong>Tampilkan titik tugas</strong><small>Penanda jemput dan antar</small></span>
        <input type="checkbox" class="switch" data-setting="markers">
    </label>
    <label class="switch-row">
        <span class="switch-text"><strong>Ikuti posisiku</strong><small>Peta bergeser mengikuti lokasimu</small></span>
        <input type="checkbox" class="switch" data-setting="follow">
    </label>
</article>
<p class="reset-wrap"><a href="#" class="back-link" data-reset>Kembalikan pengaturan awal</a></p>
<%@ include file="/WEB-INF/views/partials/driver_footer.jspf" %>
