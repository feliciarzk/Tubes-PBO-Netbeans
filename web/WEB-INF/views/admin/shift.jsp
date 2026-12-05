<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.time.LocalDate, java.time.format.DateTimeFormatter, java.util.ArrayList, java.util.List, java.util.Locale, swash.config.SwashConfig, swash.pesanan.Order" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    List<Order> orders = (List<Order>) request.getAttribute("orders");
    if (orders == null) orders = new ArrayList<>();

    int totalPesanan = orders.size();
    int selesai = 0;
    long pendapatan = 0;
    for (Order o : orders) {
        if ("selesai".equals(o.getStatus())) selesai++;
        if ("paid".equals(o.getPaymentState()) && o.getPrice() != null) pendapatan += o.getPrice();
    }
    int belumSelesai = totalPesanan - selesai;

    LocalDate today = LocalDate.now();
    String tanggalHariIni = today.format(DateTimeFormatter.ofPattern("EEEE, d MMMM yyyy", new Locale("id", "ID")));
    String todayKey = today.toString();
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manajemen Shift | SWASH Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
    <style>
        .shift-actions { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 16px; }
        .shift-actions button:disabled { opacity: .45; cursor: not-allowed; }
        .shift-badge { display: inline-block; padding: 4px 12px; border-radius: 999px; font-weight: 600; font-size: 13px; background: #e5e7eb; color: #374151; }
        .shift-badge.open { background: #dcfce7; color: #166534; }
        .shift-badge.closed { background: #fee2e2; color: #991b1b; }
        .report-meta { display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: 12px; margin: 16px 0; }
        .report-meta div { padding: 12px 14px; border: 1px solid #e5e7eb; border-radius: 10px; }
        .report-meta small { display: block; color: #6b7280; margin-bottom: 4px; }
        .report-meta strong { font-size: 18px; }
        .report-title { display: none; }

        @media print {
            .sidebar, .admin-topbar, .welcome-section, .no-print, .admin-footer, .demo-note { display: none !important; }
            .admin-layout { display: block !important; }
            .admin-main { margin: 0 !important; padding: 0 !important; width: 100% !important; }
            .panel { box-shadow: none !important; border: none !important; }
            .report-title { display: block; margin-bottom: 8px; }
        }
    </style>
</head>
<body>
<div class="admin-layout">
    <%@ include file="_nav.jspf" %>

    <main class="admin-main">
        <header class="admin-topbar">
            <div><span class="topbar-label">SWASH / ADMIN</span><h1>Manajemen Shift</h1></div>

            <div class="topbar-actions">
                <%@ include file="_notifications.jspf" %>
            </div>
        </header>

        <section class="welcome-section">
            <div>
                <p class="welcome-label">SHIFT HARI INI</p>
                <h2>Buka &amp; Tutup Toko</h2>
                <p><%= esc(tanggalHariIni) %>. Catat jam buka dan tutup, lalu cetak laporan harian setelah toko ditutup.</p>
            </div>
        </section>

        <section class="panel no-print">
            <div class="panel-heading"><div><span class="panel-eyebrow">STATUS TOKO</span><h3>Kontrol Shift</h3></div><span id="shiftBadge" class="shift-badge">Belum dibuka</span></div>
            <div class="shift-actions">
                <button type="button" id="btnBuka" class="primary-button">Buka Toko</button>
                <button type="button" id="btnTutup" class="btn btn-ghost" disabled>Tutup Toko</button>
                <button type="button" id="btnCetak" class="btn btn-ghost" disabled>Cetak Laporan Harian</button>
            </div>
            <p class="demo-note" id="shiftHint">Tekan "Buka Toko" untuk memulai shift hari ini.</p>
        </section>

        <section class="panel" id="laporanHarian">
            <h2 class="report-title">SWASH Laundry Service: Laporan Harian</h2>
            <div class="panel-heading"><div><span class="panel-eyebrow"><%= esc(tanggalHariIni.toUpperCase()) %></span><h3>Laporan Harian</h3></div></div>

            <div class="report-meta">
                <div><small>Jam Buka</small><strong id="repBuka">-</strong></div>
                <div><small>Jam Tutup</small><strong id="repTutup">-</strong></div>
                <div><small>Total Pesanan</small><strong><%= totalPesanan %></strong></div>
                <div><small>Selesai</small><strong><%= selesai %></strong></div>
                <div><small>Belum Selesai</small><strong><%= belumSelesai %></strong></div>
                <div><small>Pendapatan Lunas</small><strong><%= SwashConfig.formatRupiah(pendapatan) %></strong></div>
            </div>

            <div class="table-responsive">
                <table class="orders-table">
                    <thead><tr><th>ID Pesanan</th><th>Pelanggan</th><th>Layanan</th><th>Total</th><th>Status</th></tr></thead>
                    <tbody>
                        <% if (orders.isEmpty()) { %>
                            <tr><td colspan="5">Tidak ada pesanan hari ini.</td></tr>
                        <% } else {
                               for (Order o : orders) { %>
                            <tr>
                                <td class="order-id"><%= esc(o.getCode()) %></td>
                                <td><%= esc(o.getCustomerLabel()) %></td>
                                <td><%= esc(o.getServiceName()) %></td>
                                <td><%= o.getPrice() != null ? SwashConfig.formatRupiah(o.getPrice()) : "\u2014" %></td>
                                <td><%= esc(o.getStatusLabel()) %></td>
                            </tr>
                        <%     }
                           } %>
                    </tbody>
                </table>
            </div>
        </section>

        <footer class="admin-footer"><span>SWASH Laundry Service</span><span>Panel Administrasi</span></footer>
    </main>
</div>

<script>
    (function () {
        var KEY = 'swash_shift_<%= todayKey %>';
        var btnBuka = document.getElementById('btnBuka');
        var btnTutup = document.getElementById('btnTutup');
        var btnCetak = document.getElementById('btnCetak');
        var badge = document.getElementById('shiftBadge');
        var hint = document.getElementById('shiftHint');

        function load() { try { return JSON.parse(localStorage.getItem(KEY)) || {}; } catch (e) { return {}; } }
        function save(s) { try { localStorage.setItem(KEY, JSON.stringify(s)); } catch (e) {} }
        function jam() { return new Date().toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' }).replace(':', '.'); }

        function render() {
            var s = load();
            document.getElementById('repBuka').textContent = s.buka || '-';
            document.getElementById('repTutup').textContent = s.tutup || '-';

            btnBuka.disabled = !!s.buka;
            btnTutup.disabled = !s.buka || !!s.tutup;
            btnCetak.disabled = !s.tutup;

            badge.className = 'shift-badge';
            if (!s.buka) {
                badge.textContent = 'Belum dibuka';
                hint.textContent = 'Tekan "Buka Toko" untuk memulai shift hari ini.';
            } else if (!s.tutup) {
                badge.textContent = 'Toko buka sejak ' + s.buka;
                badge.classList.add('open');
                hint.textContent = 'Shift berjalan. Tekan "Tutup Toko" setelah semua pekerjaan hari ini selesai.';
            } else {
                badge.textContent = 'Toko tutup ' + s.tutup;
                badge.classList.add('closed');
                hint.textContent = 'Shift hari ini selesai. Silakan cetak laporan harian.';
            }
        }

        btnBuka.addEventListener('click', function () { var s = load(); s.buka = jam(); save(s); render(); });
        btnTutup.addEventListener('click', function () {
            if (!confirm('Tutup toko sekarang?')) return;
            var s = load(); s.tutup = jam(); save(s); render();
        });
        btnCetak.addEventListener('click', function () { window.print(); });
        render();
    })();
</script>
</body>
</html>
