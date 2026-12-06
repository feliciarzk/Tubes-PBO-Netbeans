package pesanan;

import java.util.concurrent.atomic.AtomicInteger;

public class Layanan {
    private static final AtomicInteger COUNTER = new AtomicInteger();

    private String kode;
    private String nama;
    private double hargaPerKg;
    private String keterangan;
    private String estimasi;

    public Layanan(String nama, double hargaPerKg) {
        this(nama, hargaPerKg, "Dicuci bersih dan dikerjakan rapi oleh tim SWASH.", "1-2 hari");
    }

    public Layanan(String nama, double hargaPerKg, String keterangan, String estimasi) {
        this.kode = String.format("LY-%03d", COUNTER.incrementAndGet());
        this.nama = nama;
        this.hargaPerKg = hargaPerKg;
        this.keterangan = keterangan;
        this.estimasi = estimasi;
    }

    public double hitungBiaya(double berat) {
        return berat * hargaPerKg;
    }

    public String getKode() { return kode; }
    public String getNama() { return nama; }
    public double getHargaPerKg() { return hargaPerKg; }
    public String getKeterangan() { return keterangan; }
    public String getEstimasi() { return estimasi; }
    public void setHargaPerKg(double hargaPerKg) { this.hargaPerKg = hargaPerKg; }
}
