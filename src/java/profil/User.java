package profil;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.LinkedHashMap;
import java.util.Map;

public abstract class User {
    private int id;
    private String kode;
    private String nama;
    private String email;
    private String password;
    protected String phone;
    private boolean sedangLogin;

    public User(int id, String kode, String nama, String email, String password, String phone) {
        this.id = id;
        this.kode = kode;
        this.nama = nama;
        this.email = email;
        this.password = hash(password);
        this.phone = phone;
    }

    public boolean login(String email, String password) {
        if (email == null || password == null) {
            return false;
        }
        boolean cocok = this.email.equalsIgnoreCase(email.trim()) && cekPassword(password);
        if (cocok) {
            sedangLogin = true;
        }
        return cocok;
    }

    public void logout() {
        sedangLogin = false;
    }

    public void updateProfil(String nama, String phone) {
        if (nama == null || nama.isBlank()) {
            throw new IllegalArgumentException("Nama wajib diisi");
        }
        this.nama = nama.trim();
        this.phone = phone == null ? "" : phone.trim();
    }

    public boolean cekPassword(String plain) {
        return plain != null && password.equals(hash(plain));
    }

    public boolean gantiPassword(String lama, String baru) {
        if (!cekPassword(lama) || baru == null || baru.length() < 6) {
            return false;
        }
        password = hash(baru);
        return true;
    }

    public abstract String getDashboardUrl();

    public abstract Map<String, String> getInfoProfil();

    protected Map<String, String> infoDasar() {
        Map<String, String> info = new LinkedHashMap<>();
        info.put("Kode", kode);
        info.put("Nama", nama);
        info.put("No. HP", phone);
        info.put("Email", email);
        return info;
    }

    public String getPeran() {
        return getClass().getSimpleName();
    }

    public int getId() { return id; }
    public String getKode() { return kode; }
    public String getNama() { return nama; }
    public String getEmail() { return email; }
    public String getPhone() { return phone; }
    public boolean isSedangLogin() { return sedangLogin; }

    public static String hash(String plain) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] bytes = md.digest(plain.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : bytes) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }
}
