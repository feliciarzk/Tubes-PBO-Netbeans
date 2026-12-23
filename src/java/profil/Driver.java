package profil;

import driver.Lokasi;
import driver.Tugas;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;

public class Driver extends User {
    private String kendaraan;
    private String plat;
    private Lokasi lokasi;
    private List<Tugas> daftarTugas = new ArrayList<>();

    public Driver(int id, String kode, String nama, String email, String password, String phone,
                  String kendaraan, String plat) {
        super(id, kode, nama, email, password, phone);
        this.kendaraan = kendaraan;
        this.plat = plat;
    }

    @Override
    public String getDashboardUrl() {
        return "/driver/dashboard";
    }

    @Override
    public Map<String, String> getInfoProfil() {
        Map<String, String> info = infoDasar();
        info.put("Kendaraan", kendaraan);
        info.put("Plat", plat);
        return info;
    }

    public void ubahKendaraan(String kendaraan, String plat) {
        this.kendaraan = kendaraan == null || kendaraan.isBlank() ? "-" : kendaraan.trim();
        this.plat = plat == null || plat.isBlank() ? "-" : plat.trim();
    }

    public boolean punyaTugasAktif() {
        for (Tugas t : daftarTugas) {
            if (!"selesai".equals(t.getStatus()) && !t.getPesanan().isDibatalkan()) {
                return true;
            }
        }
        return false;
    }

    public void tambahTugas(Tugas t) {
        daftarTugas.add(t);
    }

    public void updateLokasi(double lat, double lng) {
        if (lokasi == null) {
            lokasi = new Lokasi(lat, lng);
        } else {
            lokasi.update(lat, lng);
        }
    }

    public List<Tugas> getDaftarTugas() { return Collections.unmodifiableList(daftarTugas); }
    public Lokasi getLokasi() { return lokasi; }
    public String getKendaraan() { return kendaraan; }
    public String getPlat() { return plat; }
}
