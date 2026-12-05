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
    User user = (User) session.getAttribute("user");
    String name = (user != null && user.getName() != null) ? user.getName() : "Pelanggan";
    String kode = (user != null && user.getCode() != null && !user.getCode().trim().isEmpty())
            ? user.getCode() : String.format("PL-%03d", user != null ? user.getId() : 0);
    String initial = name.isEmpty() ? "P" : name.substring(0, 1).toUpperCase();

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
    <title>Profil | SWASH</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
    <link rel="stylesheet" href="<%= ctx %>/css/customer.css">
</head>
<body>
<div class="admin-layout">
    <%@ include file="_nav.jspf" %>

    <main class="admin-main">
        <header class="admin-topbar">
            <h1>Profil</h1>
        </header>

        <section class="welcome-section">
            <div>
                <p class="welcome-label">PENGATURAN AKUN</p>
                <h2>Profil Saya</h2>
                <p>Kelola data akun dan keamanan.</p>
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
                        <p>Pelanggan SWASH</p>
                    </div>
                </div>

                <h3 class="profile-section-title">Informasi Pribadi</h3>

                <form action="<%= ctx %>/customer/profil/update" method="POST" class="profile-form">
                    <div class="form-group">
                        <label for="name">Nama Lengkap</label>
                        <input id="name" type="text" name="name" value="<%= esc(name) %>" placeholder="Masukkan nama lengkap" required>
                    </div>

                    <div class="form-group">
                        <label for="email">Email</label>
                        <input id="email" type="email" name="email" value="<%= esc(user != null ? user.getEmail() : "") %>" placeholder="Masukkan email" required>
                    </div>

                    <div class="form-group">
                        <label for="phone">Nomor HP</label>
                        <input id="phone" type="text" name="phone" value="<%= esc(user != null ? user.getPhone() : "") %>" placeholder="Masukkan nomor HP">
                    </div>

                    <div class="form-group">
                        <label for="code">Kode Pelanggan</label>
                        <input id="code" type="text" value="<%= esc(kode) %>" readonly>
                        <small>Kode pelanggan tidak dapat diubah.</small>
                    </div>

                    <div class="form-group">
                        <label for="address">Alamat Utama</label>
                        <textarea id="address" name="address" rows="3" placeholder="Alamat jemput dan antar"><%= esc(user != null ? user.getAddress() : "") %></textarea>
                        <small>Dipakai saat kamu memilih alamat profil di pesanan.</small>
                    </div>

                    <button type="submit" class="btn-save">Simpan Perubahan</button>
                </form>
            </section>

            <section class="profile-card">
                <h3 class="profile-section-title">Keamanan Akun</h3>
                <p class="profile-note">Perbarui password secara berkala untuk menjaga keamanan akun.</p>

                <form action="<%= ctx %>/customer/profil/password" method="POST" class="profile-form">
                    <div class="form-group">
                        <label for="current_password">Password Lama</label>
                        <input id="current_password" type="password" name="current_password" placeholder="Masukkan password lama" autocomplete="current-password" required>
                    </div>

                    <div class="form-group">
                        <label for="password">Password Baru</label>
                        <input id="password" type="password" name="password" placeholder="Masukkan password baru" autocomplete="new-password" minlength="6" required>
                    </div>

                    <div class="form-group">
                        <label for="password_confirmation">Konfirmasi Password Baru</label>
                        <input id="password_confirmation" type="password" name="password_confirmation" placeholder="Ulangi password baru" autocomplete="new-password" minlength="6" required>
                    </div>

                    <button type="submit" class="btn-save">Ganti Password</button>
                </form>
            </section>

        </div>

        <footer class="admin-footer"><span>SWASH Laundry Service</span><span>Dashboard Pelanggan</span></footer>
    </main>
</div>
</body>
</html>
