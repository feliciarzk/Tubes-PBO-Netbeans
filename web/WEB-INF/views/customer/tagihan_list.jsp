<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Pembayaran"; String menuAktif = "tagihan"; %>
<%@ include file="/WEB-INF/views/partials/customer_header.jspf" %>
<% List<Pesanan> daftar = (List<Pesanan>) request.getAttribute("pesananList"); int belum = 0, lunas = 0; %>
<header class="admin-topbar"><h1>Pembayaran</h1></header>
<section class="panel">
    <div class="panel-heading"><h3>Menunggu dibayar</h3></div>
    <% for (Pesanan p : daftar) { if (p.isDibatalkan() || p.getStatus() != StatusPesanan.MENUNGGU_PEMBAYARAN) continue; belum++; %>
    <form class="bill-row" data-code="<%= H.e(p.getKode()) %>" data-service="<%= H.e(p.getLayanan().getNama()) %>" data-total="<%= H.rp(p.getHarga()) %>">
        <div class="bill-info"><strong><%= H.e(p.getKode()) %></strong> · <%= H.e(p.getLayanan().getNama()) %><small><%= H.kg(p.getBerat()) %></small></div>
        <strong><%= H.rp(p.getHarga()) %></strong>
        <div class="dd" data-dropdown>
            <input type="hidden" value="">
            <button type="button" class="dd-trigger" aria-haspopup="listbox" aria-expanded="false" aria-label="Metode pembayaran"><span class="dd-label is-placeholder">Pilih metode</span></button>
            <ul class="dd-menu" role="listbox" hidden>
                <li class="dd-item" role="option" tabindex="-1" data-value="transfer" aria-selected="false">Transfer Bank</li>
                <li class="dd-item" role="option" tabindex="-1" data-value="qris" aria-selected="false">QRIS</li>
            </ul>
        </div>
        <button type="submit" class="btn btn-primary btn-sm">Bayar</button>
    </form>
    <% } %>
    <% if (belum == 0) { %><p>Tidak ada tagihan.</p><% } %>
</section>
<section class="panel">
    <div class="panel-heading"><h3>Riwayat pembayaran</h3></div>
    <% List<Pesanan> terbayar = new ArrayList<>();
       for (Pesanan p : daftar) { if (p.getTagihan().isLunas()) terbayar.add(p); }
       terbayar.sort((x, y) -> y.getTagihan().getWaktuBayar().compareTo(x.getTagihan().getWaktuBayar()));
       for (Pesanan p : terbayar) { Tagihan t = p.getTagihan(); lunas++; %>
    <div class="bill-row"><div class="bill-info"><strong><%= H.e(p.getKode()) %></strong> · <%= H.e(p.getLayanan().getNama()) %><small><%= H.format(t.getWaktuBayar(), "dd MMM yyyy, HH.mm") %> · <%= H.e(Ui.metode(t)) %></small></div><strong><%= H.rp(t.getTotal()) %></strong></div>
    <% } %>
    <% if (lunas == 0) { %><p>Belum ada pembayaran.</p><% } %>
</section>
<div class="pay-modal" id="pay-modal" role="dialog" aria-modal="true" aria-labelledby="pay-title" hidden>
    <div class="pay-backdrop" data-close></div>
    <form method="post" action="<%= ctx %>/customer/tagihan/bayar" class="pay-card" id="pay-form" tabindex="-1">
        <input type="hidden" name="kode" id="pay-kode">
        <input type="hidden" name="metode" id="pay-method">
        <div class="pay-head"><div><h3 id="pay-title">Konfirmasi pembayaran</h3><small id="pay-order"></small></div><button type="button" class="pay-x" data-close aria-label="Tutup">&times;</button></div>
        <div class="pay-total"><span>Total</span><strong id="pay-total"></strong></div>
        <div class="transfer-box" id="pay-transfer"><div><span>BCA</span><strong>1234567890</strong><small>a.n. SWASH Laundry</small></div><button type="button" class="btn btn-ghost btn-sm" data-copy="1234567890">Salin</button></div>
        <div class="qris-box" id="pay-qris" hidden><div class="qris-img">QRIS</div><small>Scan dengan aplikasi e-wallet atau m-banking.</small></div>
        <div id="pay-sender">
            <div class="pay-field"><label for="bank">Bank pengirim</label><input id="bank" name="bank" placeholder="Contoh: BCA"></div>
            <div class="pay-field"><label for="noRekening">No. rekening pengirim</label><input id="noRekening" name="noRekening" inputmode="numeric" placeholder="8-20 digit"></div>
        </div>
        <div class="pay-actions"><button type="button" class="btn btn-ghost" data-close>Batal</button><button type="submit" class="btn btn-primary">Bayar Sekarang</button></div>
    </form>
</div>
<script src="<%= ctx %>/js/pembayaran.js"></script>
<%@ include file="/WEB-INF/views/partials/customer_footer.jspf" %>
