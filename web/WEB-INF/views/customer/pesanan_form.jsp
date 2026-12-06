<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Buat Pesanan"; String menuAktif = "pesanan/baru"; %>
<%@ include file="/WEB-INF/views/partials/customer_header.jspf" %>
<%
    List<pesanan.Layanan> layananList = (List<pesanan.Layanan>) request.getAttribute("layananList");
    String hariIni = new java.text.SimpleDateFormat("yyyy-MM-dd").format(new Date());
%>
<header class="admin-topbar"><div><h1>Buat Pesanan</h1></div></header>
<form method="post" action="<%= ctx %>/customer/pesanan/baru" class="order-form">
    <section class="panel">
        <div class="panel-heading"><h3>Pilih layanan</h3></div>
        <div class="choice-list">
        <% for (pesanan.Layanan l : layananList) { %>
            <label class="choice"><input type="radio" name="layanan" value="<%= H.e(l.getKode()) %>" required>
                <span><strong><%= H.e(l.getNama()) %></strong><small><%= H.rp(l.getHargaPerKg()) %> per kg</small></span></label>
        <% } %>
        </div>
    </section>
    <section class="panel">
        <div class="panel-heading"><h3>Pilih jasa</h3></div>
        <div class="choice-list">
            <label class="choice"><input type="radio" name="tipeAntar" value="<%= Pesanan.ANTAR_JEMPUT %>" checked><span><strong>Antar jemput</strong><small>Driver jemput dan antar kembali.</small></span></label>
            <label class="choice"><input type="radio" name="tipeAntar" value="<%= Pesanan.ANTAR_SAJA %>"><span><strong>Antar saja</strong><small>Kamu antar ke toko, kami antar kembali.</small></span></label>
        </div>
        <div id="pickup-fields" class="form-row">
            <div class="field">
                <label for="pickup_date_btn">Tanggal pickup</label>
                <div class="dd" data-dd="date" data-min="<%= hariIni %>">
                    <input type="hidden" name="tanggal" value="">
                    <button type="button" class="dd-trigger" id="pickup_date_btn" aria-haspopup="dialog" aria-expanded="false"><span class="dd-value" data-placeholder="Pilih tanggal"></span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/></svg></button>
                    <div class="dd-panel cal" hidden></div>
                </div>
                <small class="field-error" hidden>Pilih tanggal pickup.</small>
            </div>
            <div class="field">
                <label for="pickup_time_btn">Jam pickup</label>
                <div class="dd" data-dd="time">
                    <input type="hidden" name="slot" value="">
                    <button type="button" class="dd-trigger" id="pickup_time_btn" aria-haspopup="listbox" aria-expanded="false"><span class="dd-value" data-placeholder="Pilih jam"></span><svg class="dd-chev" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="m6 9 6 6 6-6"/></svg></button>
                    <ul class="dd-panel dd-list" role="listbox" hidden>
                    <% for (String s : pesanan.JadwalPickup.SLOT) { %><li role="option" tabindex="-1" data-value="<%= s %>"><%= H.slot(s) %> WIB</li><% } %>
                    </ul>
                </div>
                <small class="field-error" hidden>Pilih jam pickup.</small>
            </div>
        </div>
    </section>
    <section class="panel">
        <div class="panel-heading"><h3>Alamat</h3></div>
        <div class="choice-list">
            <label class="choice"><input type="radio" name="alamatMode" value="profil" checked><span><strong>Alamat di profil</strong><small><%= me.getAlamatProfil() == null ? "Belum diisi di Profil." : H.e(me.getAlamatProfil().getAlamatLengkap()) %></small></span></label>
            <label class="choice"><input type="radio" name="alamatMode" value="lain"><span><strong>Alamat lain</strong><small>Tulis alamat lengkap.</small></span></label>
        </div>
        <div id="address-other">
            <div class="field"><label for="jalan">Jalan</label><textarea id="jalan" name="jalan" rows="2"></textarea></div>
            <div class="field"><label for="kota">Kota</label><textarea id="kota" name="kota" rows="1"></textarea></div>
        </div>
    </section>
    <div class="form-actions"><a href="<%= ctx %>/customer/dashboard" class="btn btn-ghost">Batal</a><button type="submit" class="btn btn-primary">Buat pesanan</button></div>
</form>
<script src="<%= ctx %>/js/pesanan_form.js"></script>
<%@ include file="/WEB-INF/views/partials/customer_footer.jspf" %>
