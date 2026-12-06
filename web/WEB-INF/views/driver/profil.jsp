<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Profil"; String menuAktif = "profil"; %>
<%@ include file="/WEB-INF/views/partials/driver_header.jspf" %>
<h1 class="page-title">Profil</h1>
<p class="page-sub">Data diri dan kendaraan kamu.</p>
<article class="task-card profile-card">
    <div class="profile-head"><div class="profile-avatar"><%= H.e(Ui.inisial(me.getNama())) %></div><div><div class="profile-name"><%= H.e(me.getNama()) %></div><div class="profile-code"><%= H.e(me.getKode()) %></div></div></div>
    <div class="info-row"><span>Nama</span><strong><%= H.e(me.getNama()) %></strong></div>
    <div class="info-row"><span>ID driver</span><strong><%= H.e(me.getKode()) %></strong></div>
    <div class="info-row"><span>No. HP</span><strong><%= H.e(me.getPhone()) %></strong></div>
    <div class="info-row"><span>Kendaraan</span><strong><%= H.e(me.getKendaraan()) %></strong></div>
    <div class="info-row"><span>Plat nomor</span><strong><%= H.e(me.getPlat()) %></strong></div>
    <p class="note">Data profil diatur oleh admin. Hubungi admin kalau ada yang perlu diubah.</p>
    <a href="<%= ctx %>/logout" class="logout-btn">Keluar</a>
</article>
<%@ include file="/WEB-INF/views/partials/driver_footer.jspf" %>
