package pembayaran;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;
import pesanan.Pesanan;
import pesanan.StatusPesanan;

public class Tagihan {
    private static final AtomicInteger COUNTER = new AtomicInteger();

    private int id;
    private Pesanan pesanan;
    private double total;
    private String status;
    private Date waktuBayar;
    private List<String> riwayat = new ArrayList<>();

    public Tagihan(Pesanan pesanan) {
        this.id = COUNTER.incrementAndGet();
        this.pesanan = pesanan;
        this.total = pesanan.getHarga();
        this.status = "belum dibayar";
    }

    public boolean bayar(Pembayaran p) {
        if (p == null || isLunas()) {
            return false;
        }
        if (pesanan.getStatus() != StatusPesanan.MENUNGGU_PEMBAYARAN || pesanan.isDibatalkan()) {
            return false;
        }
        if (!p.validasi()) {
            catat(p, "gagal, data tidak valid");
            return false;
        }
        if (!p.proses(this)) {
            catat(p, "gagal, pembayaran ditolak");
            return false;
        }
        status = "lunas";
        waktuBayar = new Date();
        pesanan.ubahStatus();
        catat(p, "berhasil");
        return true;
    }

    /** Nama metode yang sudah dipakai atau sedang diajukan, "-" kalau belum ada. */
    public String getMetode() {
        for (String r : riwayat) {
            String[] bagian = r.split(" \\| ");
            if (bagian.length == 3 && "berhasil".equals(bagian[2])) {
                return bagian[1];
            }
        }
        return "-";
    }

    public Date getTanggal() {
        return waktuBayar != null ? waktuBayar : pesanan.getWaktuDibuat();
    }

    /** Dipakai data demo untuk memundurkan waktu pembayaran. */
    public void aturWaktuBayar(Date waktu) {
        if (isLunas()) {
            waktuBayar = waktu;
        }
    }

    private void catat(Pembayaran p, String hasil) {
        String waktu = new SimpleDateFormat("dd/MM/yyyy HH:mm").format(new Date());
        riwayat.add(waktu + " | " + p.getNama() + " | " + hasil);
    }

    public boolean isLunas() {
        return "lunas".equals(status);
    }

    public List<String> getRiwayat() { return Collections.unmodifiableList(riwayat); }
    public int getId() { return id; }
    public Pesanan getPesanan() { return pesanan; }
    public double getTotal() { return total; }
    public String getStatus() { return status; }
    public Date getWaktuBayar() { return waktuBayar; }
}
