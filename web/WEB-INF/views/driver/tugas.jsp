<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Tugas"; String menuAktif = "tugas"; %>
<%@ include file="/WEB-INF/views/partials/driver_header.jspf" %>
<%
    List<Tugas> daftar = (List<Tugas>) request.getAttribute("tugasList");
%>
<h1 class="page-title">Tugas Saya</h1>
<% if (daftar.isEmpty()) { %><div class="empty">Belum ada tugas dari admin.</div><% } %>
<% for (Tugas t : daftar) {
    Pesanan p = t.getPesanan();
    boolean jemput = t instanceof TugasJemput;
    String wa = Ui.wa(p.getCustomer().getPhone());
%>
<article class="task-card">
    <div class="task-top"><span class="time-pill"><%= H.slot(p.getJadwal().getSlot()) %></span><span class="chip chip-<%= jemput ? "jemput" : "antar" %>"><%= H.e(t.getJenis()) %></span></div>
    <div class="task-name"><%= H.e(p.getCustomer().getNama()) %> <span class="task-code">· <%= H.e(p.getKode()) %></span></div>
    <div class="task-meta"><i class="bi bi-geo-alt"></i><%= H.e(p.getAlamatPickup().getAlamatLengkap()) %></div>
    <div class="task-meta"><i class="bi bi-basket"></i><%= H.e(p.getLayanan().getNama()) %> · <%= H.e(t.getStatus()) %></div>
    <% if (!"selesai".equals(t.getStatus())) { %>
    <% if (!wa.isEmpty()) { %>
    <div class="action-grid">
        <a href="tel:<%= H.e(p.getCustomer().getPhone()) %>" class="btn btn-ghost"><i class="bi bi-telephone"></i>Telepon</a>
        <a href="https://wa.me/<%= wa %>" target="_blank" rel="noopener" class="btn btn-wa"><i class="bi bi-whatsapp"></i>Chat</a>
    </div>
    <% } %>
    <form method="post" action="<%= ctx %>/driver/tugas/aksi" class="stack">
        <input type="hidden" name="id" value="<%= t.getId() %>">
        <% if ("ditugaskan".equals(t.getStatus())) { %>
            <input type="hidden" name="aksi" value="mulai">
            <button class="btn btn-primary" type="submit"><%= jemput ? "Berangkat ke lokasi" : "Berangkat mengantar" %></button>
        <% } else if (jemput && p.getStatus() == StatusPesanan.MENUNGGU_PICKUP) { %>
            <input type="hidden" name="aksi" value="berat">
            <label class="field-label" for="berat<%= t.getId() %>">Berat (kg)</label>
            <input class="input" id="berat<%= t.getId() %>" type="number" step="0.1" min="0.1" name="berat" data-harga="<%= p.getLayanan().getHargaPerKg() %>" required>
            <div class="total-box"><div><small>Estimasi harga (<%= H.rp(p.getLayanan().getHargaPerKg()) %>/kg)</small><strong id="estimasi<%= t.getId() %>">-</strong></div></div>
            <button class="btn btn-primary" type="submit"><i class="bi bi-send"></i>Ajukan berat</button>
        <% } else if (!jemput) { %>
            <input type="hidden" name="aksi" value="terima">
            <label class="field-label" for="terima<%= t.getId() %>">Nama penerima</label>
            <input class="input" id="terima<%= t.getId() %>" name="penerima" required>
            <button class="btn btn-primary" type="submit">Cucian sudah diterima customer</button>
        <% } else { %>
            <p class="note">Menunggu verifikasi admin.</p>
        <% } %>
    </form>
    <% } %>
</article>
<% } %>
<script>
    // Estimasi harga = berat x harga per kg, muncul saat driver mengetik
    document.querySelectorAll('input[data-harga]').forEach(function (input) {
        var hasil = document.getElementById(input.id.replace('berat', 'estimasi'));
        input.addEventListener('input', function () {
            var total = parseFloat(input.value) * parseFloat(input.dataset.harga);
            hasil.textContent = total > 0 ? 'Rp ' + Math.round(total).toLocaleString('id-ID') : '-';
        });
    });
</script>
<%@ include file="/WEB-INF/views/partials/driver_footer.jspf" %>
