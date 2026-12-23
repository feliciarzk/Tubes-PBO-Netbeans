package repository;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;
import pesanan.Layanan;

public class LayananRepository {
    private static final List<Layanan> DAFTAR = new CopyOnWriteArrayList<>();

    static {
        DAFTAR.add(new Layanan("Cuci & Setrika", 8000,
                "Dicuci bersih, diberi pewangi, disetrika rapi, lalu dilipat.", "2 hari"));
        DAFTAR.add(new Layanan("Cuci Kering", 6000,
                "Dicuci dan dikeringkan tanpa setrika, cocok untuk pakaian harian.", "1 hari"));
        DAFTAR.add(new Layanan("Setrika Saja", 5000,
                "Pakaian sudah bersih tapi kusut? Cukup disetrika dan dilipat rapi.", "1 hari"));
    }

    public static List<Layanan> findAll() {
        return new ArrayList<>(DAFTAR);
    }

    public static Layanan findByKode(String kode) {
        for (Layanan l : DAFTAR) {
            if (l.getKode().equals(kode)) {
                return l;
            }
        }
        return null;
    }

    public static void tambah(Layanan l) {
        DAFTAR.add(l);
    }
}
