package driver;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.concurrent.atomic.AtomicInteger;
import pesanan.Pesanan;
import profil.Driver;

public abstract class Tugas {
    private static final AtomicInteger COUNTER = new AtomicInteger();

    protected int id;
    protected String waktu;
    private final Date dibuat = new Date();
    protected String status;
    protected Pesanan pesanan;
    protected Driver driver;

    public Tugas(Pesanan pesanan, Driver driver) {
        this.id = COUNTER.incrementAndGet();
        this.waktu = new SimpleDateFormat("dd/MM/yyyy HH:mm").format(new Date());
        this.pesanan = pesanan;
        this.driver = driver;
        this.status = "ditugaskan";
    }

    public abstract void jalankan();

    public abstract String getJenis();

    public void updateStatus() {
        if ("ditugaskan".equals(status)) {
            status = "berjalan";
        } else if ("berjalan".equals(status)) {
            status = "selesai";
        } else {
            throw new IllegalStateException("Tugas sudah selesai");
        }
    }

    public String getDetail() {
        return getJenis() + " " + pesanan.getKode() + " untuk " + pesanan.getCustomer().getNama()
                + " di " + pesanan.getAlamatPickup().getAlamatLengkap();
    }

    public int getId() { return id; }
    public String getWaktu() { return waktu; }
    public Date getDibuat() { return dibuat; }
    public String getStatus() { return status; }
    public Pesanan getPesanan() { return pesanan; }
    public Driver getDriver() { return driver; }
}
