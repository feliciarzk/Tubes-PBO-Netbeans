<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="swash.profil.User" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    User admin = (User) session.getAttribute("user");
    String name = (admin != null && admin.getName() != null) ? admin.getName() : "Administrator";
    String initial = name.isEmpty() ? "A" : name.substring(0, 1).toUpperCase();
    String kode = (admin != null && admin.getCode() != null && !admin.getCode().trim().isEmpty()) ? admin.getCode() : "AD-001";

    String flashSuccess = (String) session.getAttribute("flashSuccess");
    String flashError = (String) session.getAttribute("flashError");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");
    if (flashError != null) session.removeAttribute("flashError");
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manajemen Profil | SWASH</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
</head>

<body>
<div class="admin-layout">

    <%@ include file="_nav.jspf" %>

    <main class="admin-main">

        <header class="admin-topbar">
            <div>
                <span class="topbar-label">SWASH / ADMIN</span>
                <h1>Manajemen Profil</h1>
            </div>
        </header>

        <section class="welcome-section">
            <div>
                <p class="welcome-label">PENGATURAN AKUN</p>
                <h2>Profil Administrator</h2>
                <p>Kelola informasi pribadi dan keamanan akun administrator SWASH.</p>
            </div>
        </section>

        <% if (flashSuccess != null) { %>
            <div class="profile-alert success"><%= esc(flashSuccess) %></div>
        <% } %>

        <% if (flashError != null) { %>
            <div class="profile-alert error">
                <strong>Terjadi kesalahan:</strong>
                <ul>
                    <li><%= esc(flashError) %></li>
                </ul>
            </div>
        <% } %>

        <div class="profile-page">

            <section class="profile-card">
                <div class="profile-heading">
                    <div class="profile-avatar-large"><%= initial %></div>
                    <div>
                        <h3><%= esc(name) %></h3>
                        <p>Administrator SWASH</p>
                    </div>
                </div>

                <h3 class="profile-section-title">Informasi Pribadi</h3>

                <form action="<%= ctx %>/admin/profil/update" method="POST" class="profile-form">
                    <div class="form-group">
                        <label>Nama Lengkap</label>
                        <input type="text" name="name" value="<%= esc(name) %>" placeholder="Masukkan nama lengkap" required>
                    </div>

                    <div class="form-group">
                        <label>Email</label>
                        <input type="email" name="email" value="<%= esc(admin != null ? admin.getEmail() : "") %>" placeholder="Masukkan email" required>
                    </div>

                    <div class="form-group">
                        <label>Nomor HP</label>
                        <input type="text" name="phone" value="<%= esc(admin != null ? admin.getPhone() : "") %>" placeholder="Masukkan nomor HP">
                    </div>

                    <div class="form-group">
                        <label>Kode Admin</label>
                        <input type="text" value="<%= esc(kode) %>" readonly>
                        <small>Kode admin tidak dapat diubah.</small>
                    </div>

                    <div class="form-group">
                        <label>Shift</label>
                        <input type="text" value="Pagi / Sore" readonly>
                        <small>Informasi shift dikelola melalui Manajemen Shift.</small>
                    </div>

                    <button type="submit" class="btn-save">Simpan Perubahan</button>
                </form>
            </section>

            <section class="profile-card">
                <h3 class="profile-section-title">Keamanan Akun</h3>

                <p style="font-size:13px; color:#7b8494; margin-top:-10px; margin-bottom:22px;">
                    Perbarui password secara berkala untuk menjaga keamanan akun.
                </p>

                <form action="<%= ctx %>/admin/profil/password" method="POST" class="profile-form">
                    <div class="form-group">
                        <label>Password Lama</label>
                        <input type="password" name="current_password" placeholder="Masukkan password lama" autocomplete="current-password" required>
                    </div>

                    <div class="form-group">
                        <label>Password Baru</label>
                        <input type="password" name="password" placeholder="Masukkan password baru" autocomplete="new-password" required>
                    </div>

                    <div class="form-group">
                        <label>Konfirmasi Password Baru</label>
                        <input type="password" name="password_confirmation" placeholder="Ulangi password baru" autocomplete="new-password" required>
                    </div>

                    <button type="submit" class="btn-save">Ganti Password</button>
                </form>

                <h3 class="profile-section-title">Sesi Akun</h3>

                <form action="<%= ctx %>/logout" method="POST" class="profile-form">
                    <button type="submit" class="btn-save btn-logout">Keluar</button>
                </form>
            </section>

        </div>

        <footer class="admin-footer">
            <span>SWASH Laundry Service</span>
            <span>Panel Administrasi</span>
        </footer>

    </main>
</div>

<script src="<%= ctx %>/js/admin.js"></script>
</body>
</html>
