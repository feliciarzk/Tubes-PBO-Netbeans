<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="driver-location-url" content="<%= ctx %>/driver/lokasi">
    <title>Pengaturan | SWASH</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/driver.css">
</head>
<body>
    <%@ include file="_header.jspf" %>

    <main class="driver-wrap">
        <h1 class="page-title">Pengaturan</h1>
        <p class="page-sub">Tersimpan di HP ini.</p>

        <article class="task-card">
            <h2 class="card-title">Lokasi</h2>

            <label class="switch-row">
                <span class="switch-text">
                    <strong>Bagikan lokasi ke admin</strong>
                    <small data-track-status data-state="off">Pelacakan mati</small>
                </span>
                <input type="checkbox" class="switch" data-setting="share">
            </label>

            <details class="more">
                <summary>Lanjutan</summary>

                <label class="switch-row">
                    <span class="switch-text"><strong>Akurasi tinggi (GPS)</strong><small>Lebih akurat, baterai lebih cepat habis</small></span>
                    <input type="checkbox" class="switch" data-setting="accurate">
                </label>
                <label class="switch-row">
                    <span class="switch-text"><strong>Kirim setiap</strong><small>Makin sering, makin boros baterai dan data</small></span>
                    <select class="select" data-setting="interval">
                        <option value="5">5 detik</option>
                        <option value="10">10 detik</option>
                        <option value="30">30 detik</option>
                        <option value="60">60 detik</option>
                    </select>
                </label>

                <div class="coords" data-track-coords></div>
                <button type="button" class="btn btn-ghost" data-action="test-location"><i class="bi bi-crosshair"></i>Tes baca lokasi</button>
            </details>

            <p class="note">Lokasi terkirim selama halaman ini terbuka. Butuh izin lokasi dari browser, serta HTTPS atau localhost.</p>
        </article>

        <article class="task-card">
            <h2 class="card-title">Peta</h2>
            <label class="switch-row">
                <span class="switch-text"><strong>Tampilkan titik tugas</strong><small>Penanda jemput dan antar</small></span>
                <input type="checkbox" class="switch" data-setting="showTasks">
            </label>
            <label class="switch-row">
                <span class="switch-text"><strong>Ikuti posisiku</strong><small>Peta bergeser mengikuti lokasimu</small></span>
                <input type="checkbox" class="switch" data-setting="follow">
            </label>
        </article>

        <button type="button" class="btn btn-text" data-action="reset">Kembalikan pengaturan awal</button>
    </main>

    <%@ include file="_bottom.jspf" %>
</body>
</html>
