<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Layanan"; String menuAktif = "layanan"; %>
<%@ include file="/WEB-INF/views/partials/admin_header.jspf" %>
<% List<Layanan> daftar = (List<Layanan>) request.getAttribute("layananList"); %>
<section class="panel orders-panel"><div class="panel-heading orders-heading"><div><span class="panel-eyebrow">HARGA</span><h3>Daftar Layanan</h3></div></div>
<div class="table-responsive"><table class="orders-table"><thead><tr><th>Kode</th><th>Nama</th><th>Harga per kg</th><th>Ubah harga</th></tr></thead><tbody>
<% for (Layanan l : daftar) { %>
<tr><td class="order-id"><%= H.e(l.getKode()) %></td><td><%= H.e(l.getNama()) %></td><td><%= H.rp(l.getHargaPerKg()) %></td>
<td><form method="post" action="<%= ctx %>/admin/layanan/harga"><input type="hidden" name="kode" value="<%= H.e(l.getKode()) %>"><label class="sr-only" for="harga-<%= H.e(l.getKode()) %>">Harga baru <%= H.e(l.getKode()) %></label><input class="od-search" id="harga-<%= H.e(l.getKode()) %>" name="harga" placeholder="Harga baru" required> <button class="btn btn-primary btn-sm" type="submit">Simpan</button></form></td></tr>
<% } %></tbody></table></div>
</section>
<section class="panel orders-panel"><div class="panel-heading orders-heading"><div><span class="panel-eyebrow">BARU</span><h3>Tambah Layanan</h3></div></div>
<form method="post" action="<%= ctx %>/admin/layanan/tambah" class="od-tools"><label class="sr-only" for="layanan-nama">Nama layanan</label><input class="od-search" id="layanan-nama" name="nama" placeholder="Nama layanan" required><label class="sr-only" for="layanan-harga">Harga per kg</label><input class="od-search" id="layanan-harga" name="harga" placeholder="Harga per kg" required><button class="btn btn-primary btn-sm" type="submit">Tambah</button></form>
</section>

<%@ include file="/WEB-INF/views/partials/admin_footer.jspf" %>
