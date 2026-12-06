package driver;

import pesanan.Pesanan;
import profil.Driver;

public class TugasJemput extends Tugas {
    private double beratTimbang;

    public TugasJemput(Pesanan pesanan, Driver driver) {
        super(pesanan, driver);
    }

    @Override
    public void jalankan() {
        if (!"ditugaskan".equals(status)) {
            throw new IllegalStateException("Tugas sudah dijalankan");
        }
        updateStatus();
    }

    public void inputBerat(double berat) {
        if (!"berjalan".equals(status)) {
            throw new IllegalStateException("Mulai tugas jemput terlebih dahulu");
        }
        pesanan.setBerat(berat);
        pesanan.hitungHarga();
        pesanan.ubahStatus();
        beratTimbang = berat;
        updateStatus();
    }

    @Override
    public String getJenis() {
        return "Jemput";
    }

    public double getBeratTimbang() { return beratTimbang; }
}
