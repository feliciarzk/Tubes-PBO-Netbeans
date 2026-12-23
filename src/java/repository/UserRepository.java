package repository;

import driver.Tugas;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CopyOnWriteArrayList;
import profil.Admin;
import profil.Alamat;
import profil.Customer;
import profil.Driver;
import profil.User;

public class UserRepository {
    private static final List<User> USERS = new CopyOnWriteArrayList<>();
    private static final Map<String, Integer> COUNTER = new HashMap<>();
    private static int nextId = 1;

    static {
        USERS.add(new Admin(nextId(), kode("AD"), "Admin SWASH", "admin@swash.test", "password",
                "081234567801", "Pagi"));
        USERS.add(new Driver(nextId(), kode("DR"), "Bagas Pratama", "driver@swash.test", "password",
                "081234567800", "Motor", "L 1234 AB"));
        USERS.add(new Driver(nextId(), kode("DR"), "Dimas Saputra", "dimas@swash.test", "driver123",
                "081234567803", "Motor", "L 5678 CD"));
        USERS.add(new Customer(nextId(), kode("PL"), "Pelanggan", "pelanggan@swash.test", "password",
                "081234567802", new Alamat("Jl. Contoh No. 1", "Surabaya")));
    }

    private static synchronized int nextId() {
        return nextId++;
    }

    private static synchronized String kode(String prefix) {
        int n = COUNTER.merge(prefix, 1, Integer::sum);
        return String.format("%s-%03d", prefix, n);
    }

    public static User authenticate(String email, String password) {
        for (User u : USERS) {
            if (u.login(email, password)) {
                return u;
            }
        }
        return null;
    }

    public static String registerCustomer(String nama, String email, String phone, String password,
                                          String konfirmasi, String jalan, String kota) {
        if (nama == null || nama.isBlank()) {
            return "Nama wajib diisi";
        }
        if (email == null || !email.trim().matches("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+$")) {
            return "Format email tidak valid";
        }
        if (findByEmail(email) != null) {
            return "Email sudah terdaftar";
        }
        if (password == null || password.length() < 6) {
            return "Password minimal 6 karakter";
        }
        if (!password.equals(konfirmasi)) {
            return "Konfirmasi password tidak sama";
        }
        Alamat alamat = null;
        boolean adaAlamat = (jalan != null && !jalan.isBlank()) || (kota != null && !kota.isBlank());
        if (adaAlamat) {
            alamat = new Alamat(jalan, kota);
            if (!alamat.validasi()) {
                return "Jalan dan kota wajib diisi";
            }
        }
        USERS.add(new Customer(nextId(), kode("PL"), nama.trim(), email.trim(), password,
                phone == null ? "" : phone.trim(), alamat));
        return null;
    }

    public static Driver tambahDriver(String nama, String email, String phone, String password,
                                      String kendaraan, String plat) {
        if (nama == null || nama.isBlank()) {
            throw new IllegalArgumentException("Nama driver wajib diisi");
        }
        if (email == null || !email.trim().matches("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+$")) {
            throw new IllegalArgumentException("Format email tidak valid");
        }
        if (findByEmail(email) != null) {
            throw new IllegalArgumentException("Email sudah terdaftar");
        }
        if (password == null || password.length() < 8) {
            throw new IllegalArgumentException("Password minimal 8 karakter");
        }
        Driver d = new Driver(nextId(), kode("DR"), nama.trim(), email.trim(), password,
                phone == null ? "" : phone.trim(), isi(kendaraan), isi(plat));
        USERS.add(d);
        return d;
    }

    private static String isi(String s) {
        return s == null || s.isBlank() ? "-" : s.trim();
    }

    public static void hapus(User u) {
        if (u instanceof Driver && ((Driver) u).punyaTugasAktif()) {
            throw new IllegalStateException("Driver masih punya tugas aktif");
        }
        USERS.remove(u);
    }

    public static User findByEmail(String email) {
        if (email == null) {
            return null;
        }
        for (User u : USERS) {
            if (u.getEmail().equalsIgnoreCase(email.trim())) {
                return u;
            }
        }
        return null;
    }

    public static User findByKode(String kode) {
        for (User u : USERS) {
            if (u.getKode().equals(kode)) {
                return u;
            }
        }
        return null;
    }

    public static List<Driver> drivers() {
        List<Driver> hasil = new ArrayList<>();
        for (User u : USERS) {
            if (u instanceof Driver) {
                hasil.add((Driver) u);
            }
        }
        return hasil;
    }

    public static Tugas findTugas(int id) {
        for (Driver d : drivers()) {
            for (Tugas t : d.getDaftarTugas()) {
                if (t.getId() == id) {
                    return t;
                }
            }
        }
        return null;
    }
}
