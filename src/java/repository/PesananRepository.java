package repository;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;
import pesanan.Pesanan;
import profil.Customer;

public class PesananRepository {
    private static final List<Pesanan> DAFTAR = new CopyOnWriteArrayList<>();

    static {
        DemoData.isi(DAFTAR);
    }

    public static List<Pesanan> findAll() {
        return new ArrayList<>(DAFTAR);
    }

    public static Pesanan findByKode(String kode) {
        for (Pesanan p : DAFTAR) {
            if (p.getKode().equals(kode)) {
                return p;
            }
        }
        return null;
    }

    public static List<Pesanan> findByCustomer(Customer c) {
        List<Pesanan> hasil = new ArrayList<>();
        for (Pesanan p : DAFTAR) {
            if (p.getCustomer() == c) {
                hasil.add(p);
            }
        }
        return hasil;
    }

    public static void tambah(Pesanan p) {
        DAFTAR.add(p);
    }
}
