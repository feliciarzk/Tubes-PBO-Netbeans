<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.ArrayList, java.util.List, swash.config.SwashConfig, swash.pesanan.Order" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    private String rpRingkas(long n) {
        if (n >= 1000000L) {
            return String.format(new java.util.Locale("id", "ID"), "Rp%.1f jt", n / 1000000.0);
        }
        return SwashConfig.formatRupiah(n);
    }
%>
<%
    String ctx = request.getContextPath();
    List<Order> paymentOrders = (List<Order>) request.getAttribute("paymentOrders");
    if (paymentOrders == null) paymentOrders = new ArrayList<>();

    String flashSuccess = (String) session.getAttribute("flashSuccess");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");

    int jumlahLunas = 0;
    long pendapatan = 0;
    for (Order o : paymentOrders) {
        if ("paid".equals(o.getPaymentState())) {
            jumlahLunas++;
            if (o.getPrice() != null) pendapatan += o.getPrice();
        }
    }
    int jumlahBelum = paymentOrders.size() - jumlahLunas;
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pembayaran | SWASH Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
    <style>
        .pay-search { width:300px; max-width:100%; padding:.65rem 1rem; border:1px solid #d5e2e5; border-radius:12px; background:#f7fafb; font:inherit; font-size:.92rem; color:#16323f; outline:none; transition:border-color .15s, box-shadow .15s, background .15s; }
        .pay-search::placeholder { color:#8aa0ab; }
        .pay-search:hover { border-color:#b9ccd1; }
        .pay-search:focus { background:#fff; border-color:#0a9e9a; box-shadow:0 0 0 3px rgba(10,158,154,.15); }
        .pay-flash { background:#e6f6f5; color:#087f7c; border-radius:12px; padding:.7rem 1rem; margin-bottom:1rem; font-weight:600; display:none; }
        .pay-flash.show { display:block; }
        .pay-btn { padding:.45rem .95rem; border:0; border-radius:10px; font:inherit; font-weight:700; font-size:.85rem; cursor:pointer; background:#0a9e9a; color:#fff; }
        .pay-btn:hover { background:#087f7c; }
        .pay-btn.ghost { background:#fff; color:#087f7c; border:1px solid #cfdde0; }
        .pay-btn.ghost:hover { background:#f2f8f8; }
        .pay-muted { color:#6b8290; font-size:.85rem; }
        .pay-modal { position:fixed; inset:0; background:rgba(15,30,40,.55); display:none; align-items:center; justify-content:center; padding:1rem; z-index:50; }
        .pay-modal.open { display:flex; }
        .pay-dialog { background:#fff; border-radius:18px; width:100%; max-width:460px; max-height:92vh; overflow-y:auto; padding:1.4rem; }
        .pay-dialog h3 { margin:0 0 .2rem; }
        .pay-detail { display:grid; grid-template-columns:auto 1fr; gap:.35rem 1rem; margin:1rem 0; font-size:.92rem; }
        .pay-detail dt { color:#6b8290; }
        .pay-detail dd { margin:0; font-weight:600; text-align:right; }
        .pay-proof { border:1px dashed #cfdde0; border-radius:14px; min-height:220px; display:flex; align-items:center; justify-content:center; overflow:hidden; background:#f7fafb; margin-bottom:1rem; }
        .pay-proof img { width:100%; height:auto; display:block; }
        .pay-proof span, .pay-proof a { color:#6b8290; font-size:.9rem; padding:1rem; text-align:center; }
        .pay-proof a { color:#087f7c; font-weight:700; }
        .pay-actions { display:flex; gap:.6rem; justify-content:flex-end; }
        .pay-reject { display:flex; gap:.6rem; margin-top:.8rem; }
        .pay-reject input { flex:1; padding:.5rem .8rem; border:1px solid #d5e2e5; border-radius:10px; font:inherit; font-size:.88rem; }
    </style>
</head>
<body>
<div class="admin-layout">
    <%@ include file="_nav.jspf" %>

    <main class="admin-main">
        <header class="admin-topbar">
            <div><span class="topbar-label">SWASH / ADMIN</span><h1>Pembayaran</h1></div>

            <div class="topbar-actions">
                <%@ include file="_notifications.jspf" %>
            </div>
        </header>

        <section class="welcome-section">
            <div>
                <p class="welcome-label">TRANSAKSI</p>
                <h2>Data Pembayaran</h2>
                <p>Cek bukti pembayaran tiap pesanan, lalu verifikasi atau tolak.</p>
            </div>
        </section>

        <section class="stats-grid">
            <article class="stat-card"><div class="stat-heading"><span>Total Transaksi</span></div><strong class="stat-value"><%= paymentOrders.size() %></strong><p>Transaksi tercatat</p></article>
            <article class="stat-card"><div class="stat-heading"><span>Sudah Lunas</span></div><strong class="stat-value"><%= jumlahLunas %></strong><p>Pembayaran terverifikasi</p></article>
            <article class="stat-card"><div class="stat-heading"><span>Belum Lunas</span></div><strong class="stat-value"><%= jumlahBelum %></strong><p>Menunggu bukti atau verifikasi</p></article>
            <article class="stat-card"><div class="stat-heading"><span>Pendapatan Lunas</span></div><strong class="stat-value stat-money"><%= rpRingkas(pendapatan) %></strong><p>Dari pembayaran terverifikasi</p></article>
        </section>

        <section class="panel orders-panel">
            <div class="panel-heading orders-heading">
                <div><span class="panel-eyebrow">RIWAYAT TRANSAKSI</span><h3>Daftar Pembayaran</h3></div>
                <input type="search" class="pay-search" placeholder="Cari pesanan, pelanggan, atau status" aria-label="Cari pembayaran" oninput="filterRows(this.value, 'paymentRows')">
            </div>

            <div class="pay-flash<%= flashSuccess != null ? " show" : "" %>" id="payFlash"><%= esc(flashSuccess) %></div>

            <div class="table-responsive">
                <table class="orders-table">
                    <thead>
                        <tr><th>ID Transaksi</th><th>ID Pesanan</th><th>Pelanggan</th><th>Metode</th><th>Total</th><th>Tanggal</th><th>Status</th><th>Aksi</th></tr>
                    </thead>
                    <tbody id="paymentRows">
                        <% if (paymentOrders.isEmpty()) { %>
                            <tr><td colspan="8">Belum ada transaksi.</td></tr>
                        <% } else {
                               for (Order o : paymentOrders) {
                                   String st = o.getPaymentState();
                                   String stLabel;
                                   if ("paid".equals(st)) stLabel = "Lunas";
                                   else if ("review".equals(st)) stLabel = "Perlu Verifikasi";
                                   else if ("rejected".equals(st)) stLabel = "Ditolak";
                                   else stLabel = "Menunggu";

                                   String stClass;
                                   if ("paid".equals(st)) stClass = "status-complete";
                                   else if ("review".equals(st)) stClass = "status-payment";
                                   else stClass = "status-waiting";

                                   String trx = String.format("TRX-%05d", o.getId());
                                   String tgl = o.getPaidAt() != null ? o.getPaidAt().substring(0, Math.min(10, o.getPaidAt().length()))
                                           : (o.getCreatedAt() != null ? o.getCreatedAt().substring(0, Math.min(10, o.getCreatedAt().length())) : "-");
                                   String proofUrl = (o.getPaymentProof() != null && !o.getPaymentProof().trim().isEmpty()) ? (ctx + "/" + o.getPaymentProof()) : "";
                                   boolean isPdf = proofUrl.toLowerCase().endsWith(".pdf");
                        %>
                            <tr data-id="<%= o.getId() %>"
                                data-trx="<%= trx %>"
                                data-order="<%= esc(o.getCode()) %>"
                                data-pelanggan="<%= esc(o.getCustomerLabel()) %>"
                                data-metode="<%= esc(o.getPaymentMethodLabel()) %>"
                                data-total="<%= o.getPrice() != null ? o.getPrice() : 0 %>"
                                data-tanggal="<%= esc(tgl) %>"
                                data-status="<%= esc(st) %>"
                                data-status-label="<%= stLabel %>"
                                data-bukti="<%= esc(proofUrl) %>"
                                data-bukti-pdf="<%= isPdf ? "1" : "" %>"
                                data-pengirim="<%= esc(o.getPaymentSender()) %>"
                                data-catatan="<%= esc(o.getPaymentNote()) %>"
                                data-alasan="<%= esc(o.getPaymentRejectReason()) %>">
                                <td><%= trx %></td>
                                <td class="order-id"><%= esc(o.getCode()) %></td>
                                <td><%= esc(o.getCustomerLabel()) %></td>
                                <td><%= esc(o.getPaymentMethodLabel()) %></td>
                                <td><%= o.getPrice() != null ? SwashConfig.formatRupiah(o.getPrice()) : "-" %></td>
                                <td><%= esc(tgl) %></td>
                                <td><span class="order-status <%= stClass %>"><%= stLabel %></span></td>
                                <td>
                                    <% if ("review".equals(st)) { %>
                                        <button type="button" class="pay-btn" data-open>Cek Bukti</button>
                                    <% } else if (!proofUrl.isEmpty()) { %>
                                        <button type="button" class="pay-btn ghost" data-open>Lihat Bukti</button>
                                    <% } else if ("waiting".equals(st)) { %>
                                        <span class="pay-muted">Belum ada bukti</span>
                                    <% } else { %>
                                        <span class="pay-muted">&mdash;</span>
                                    <% } %>
                                </td>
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

<div class="pay-modal" id="payModal" aria-hidden="true">
    <div class="pay-dialog" role="dialog" aria-modal="true" aria-labelledby="payTitle">
        <h3 id="payTitle">Bukti Pembayaran</h3>
        <span class="pay-muted" id="payOrder"></span>
        <dl class="pay-detail">
            <dt>Pelanggan</dt><dd id="payPelanggan"></dd>
            <dt>Metode</dt><dd id="payMetode"></dd>
            <dt>Total</dt><dd id="payTotal"></dd>
            <dt>Tanggal</dt><dd id="payTanggal"></dd>
            <dt>Status</dt><dd id="payStatus"></dd>
            <dt id="dtPengirim" hidden>Pengirim</dt><dd id="payPengirim" hidden></dd>
            <dt id="dtCatatan" hidden>Catatan</dt><dd id="payCatatan" hidden></dd>
            <dt id="dtAlasan" hidden>Ditolak karena</dt><dd id="payAlasan" hidden></dd>
        </dl>
        <div class="pay-proof" id="payProof"></div>

        <div id="payReview" hidden>
            <div class="pay-actions">
                <button type="button" class="pay-btn ghost" onclick="tutupModal()">Tutup</button>
                <form method="POST" id="payVerifyForm" style="margin:0">
                    <button type="submit" class="pay-btn">Verifikasi</button>
                </form>
            </div>

            <form method="POST" id="payRejectForm" class="pay-reject">
                <input type="text" name="reason" maxlength="200" placeholder="Alasan penolakan" required>
                <button type="submit" class="pay-btn ghost">Tolak</button>
            </form>
        </div>

        <div class="pay-actions" id="payCloseOnly" hidden>
            <button type="button" class="pay-btn ghost" onclick="tutupModal()">Tutup</button>
        </div>
    </div>
</div>

<script>
var urlVerifikasi = '<%= ctx %>/admin/pembayaran/verifikasi?id=__ID__';
var urlTolak = '<%= ctx %>/admin/pembayaran/tolak?id=__ID__';

function rupiah(n) { return 'Rp' + Number(n).toLocaleString('id-ID'); }

function filterRows(q, id) {
    document.querySelectorAll('#' + id + ' tr').forEach(function (r) {
        r.style.display = r.innerText.toLowerCase().includes(q.toLowerCase()) ? '' : 'none';
    });
}

function isiOpsional(id, nilai) {
    var dd = document.getElementById('pay' + id);
    var dt = document.getElementById('dt' + id);
    dd.textContent = nilai || '';
    dd.hidden = !nilai;
    dt.hidden = !nilai;
}

function bukaModal(row) {
    var d = row.dataset;

    document.getElementById('payOrder').textContent = d.order + ' \u00b7 ' + d.trx;
    document.getElementById('payPelanggan').textContent = d.pelanggan;
    document.getElementById('payMetode').textContent = d.metode;
    document.getElementById('payTotal').textContent = rupiah(d.total);
    document.getElementById('payTanggal').textContent = d.tanggal;
    document.getElementById('payStatus').textContent = d.statusLabel;
    isiOpsional('Pengirim', d.pengirim);
    isiOpsional('Catatan', d.catatan);
    isiOpsional('Alasan', d.alasan);

    var proof = document.getElementById('payProof');
    proof.innerHTML = '';

    if (d.bukti && d.buktiPdf) {
        var link = document.createElement('a');
        link.href = d.bukti;
        link.target = '_blank';
        link.textContent = 'Buka bukti (PDF)';
        proof.appendChild(link);
    } else if (d.bukti) {
        var img = document.createElement('img');
        img.alt = 'Bukti pembayaran ' + d.order;
        img.onerror = function () { proof.innerHTML = '<span>File bukti tidak bisa dimuat.</span>'; };
        img.src = d.bukti;
        proof.appendChild(img);
    } else {
        proof.innerHTML = '<span>Tidak ada bukti yang diunggah.</span>';
    }

    var review = d.status === 'review';
    document.getElementById('payReview').hidden = !review;
    document.getElementById('payCloseOnly').hidden = review;
    document.getElementById('payVerifyForm').action = urlVerifikasi.replace('__ID__', d.id);
    document.getElementById('payRejectForm').action = urlTolak.replace('__ID__', d.id);
    document.getElementById('payRejectForm').reset();

    var modal = document.getElementById('payModal');
    modal.classList.add('open');
    modal.setAttribute('aria-hidden', 'false');
}

function tutupModal() {
    var modal = document.getElementById('payModal');
    modal.classList.remove('open');
    modal.setAttribute('aria-hidden', 'true');
}

document.getElementById('paymentRows').addEventListener('click', function (e) {
    var btn = e.target.closest('[data-open]');
    if (btn) bukaModal(btn.closest('tr'));
});
document.getElementById('payModal').addEventListener('click', function (e) { if (e.target === this) tutupModal(); });
document.addEventListener('keydown', function (e) { if (e.key === 'Escape') tutupModal(); });
setTimeout(function () { document.getElementById('payFlash').classList.remove('show'); }, 4000);
</script>
</body>
</html>
