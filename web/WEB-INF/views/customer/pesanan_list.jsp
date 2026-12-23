<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Pesanan Saya"; String menuAktif = "pesanan"; %>
<%@ include file="/WEB-INF/views/partials/customer_header.jspf" %>
<% List<Pesanan> daftar = (List<Pesanan>) request.getAttribute("pesananList"); %>
<header class="admin-topbar"><h1>Pesanan Saya</h1></header>
<section class="panel">
<% if (daftar.isEmpty()) { %>
    <p>Belum ada pesanan.</p><a href="<%= ctx %>/customer/pesanan/baru" class="btn btn-primary">Buat pesanan pertama</a>
<% } else { %>
    <div class="table-responsive"><table class="orders-table">
        <thead><tr><th>Kode</th><th>Layanan</th><th>Jasa</th><th>Berat</th><th>Total</th><th>Estimasi Tiba</th><th>Status</th><th>Aksi</th></tr></thead>
        <tbody>
        <% for (Pesanan p : daftar) { %>
        <tr><td class="order-id"><%= H.e(p.getKode()) %></td><td><%= H.e(p.getLayanan().getNama()) %></td><td><%= H.e(p.getTipeAntar()) %></td>
            <td><%= H.kg(p.getBerat()) %></td><td><%= H.rp(p.getHarga()) %></td>
            <td><% if (Ui.target(p) != null) { %><%= H.tglJam(Ui.target(p)) %><% } else { %><small class="eta-left">Setelah dibayar</small><% } %></td>
            <td><span class="order-status <%= Ui.kelas(p) %>"><%= H.e(Ui.label(p)) %></span><% if (Ui.telat(p)) { %> <span class="order-status status-late">Terlambat</span><% } %></td>
            <td><a href="<%= ctx %>/customer/pesanan/detail?kode=<%= H.e(p.getKode()) %>" class="text-action">Detail</a></td></tr>
        <% } %>
        </tbody>
    </table></div>
<% } %>
</section>
<%@ include file="/WEB-INF/views/partials/customer_footer.jspf" %>
