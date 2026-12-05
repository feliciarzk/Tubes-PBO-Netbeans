package swash.pesanan;

import swash.config.SwashConfig;

public class Layanan {
    private final String kode;
    private final String nama;
    private final int hargaPerKg;

    public Layanan(String kode, String nama, int hargaPerKg) {
        this.kode = kode;
        this.nama = nama;
        this.hargaPerKg = hargaPerKg;
    }

    public static Layanan fromKode(String kode) {
        String key = (kode == null || kode.isBlank()) ? "cuci_setrika" : kode;
        return new Layanan(key, SwashConfig.getServiceName(key), SwashConfig.getServicePrice(key));
    }

    public int hitungBiaya(double beratKg) {
        if (beratKg <= 0) {
            throw new IllegalArgumentException("Berat cucian harus lebih dari 0 kg.");
        }
        return (int) Math.round(beratKg * hargaPerKg);
    }

    public String getKode() { return kode; }
    public String getNama() { return nama; }
    public int getHargaPerKg() { return hargaPerKg; }
}
