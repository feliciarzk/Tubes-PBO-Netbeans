package pesanan;

import driver.Tugas;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;
import pembayaran.Tagihan;
import profil.Alamat;
import profil.Customer;

public class Pesanan {
    public static final String ANTAR_JEMPUT = "Antar-Jemput";
    public static final String ANTAR_SAJA = "Antar Saja";

    public static final String AMBIL_SENDIRI = "Ambil di Toko";
    public static final String ONLINE = "Online";
    public static final String OFFLINE = "Offline";

    private static final AtomicInteger COUNTER = new AtomicInteger();

    private String kode;
    private String tipeAntar;
    private double berat;
    private double harga;
    private StatusPesanan status;
    private Customer customer;
    private Layanan layanan;
    private JadwalPickup jadwal;
    private Alamat alamatPickup;
    private Tagihan tagihan;
    private boolean dibatalkan;
    private String sumber = ONLINE;
    private boolean dikonfirmasi;
    private Date waktuDibuat = new Date();
    private List<Tugas> daftarTugas = new ArrayList<>();

    public Pesanan(Customer customer, Layanan layanan, JadwalPickup jadwal, Alamat alamatPickup,
                   String tipeAntar) {
        if (customer == null || layanan == null) {
            throw new IllegalArgumentException("Customer dan layanan wajib dipilih");
        }
        if (jadwal == null || !jadwal.isTersedia()) {
            throw new IllegalArgumentException("Jadwal pickup tidak tersedia");
        }
        if (alamatPickup == null || !alamatPickup.validasi()) {
            throw new IllegalArgumentException("Alamat pickup wajib diisi");
        }
        if (!ANTAR_JEMPUT.equals(tipeAntar) && !ANTAR_SAJA.equals(tipeAntar)) {
            throw new IllegalArgumentException("Tipe antar tidak valid");
        }
        this.customer = customer;
        this.layanan = layanan;
        this.jadwal = jadwal;
        this.alamatPickup = alamatPickup;
        this.tipeAntar = tipeAntar;
        this.status = StatusPesanan.MENUNGGU_PICKUP;
        this.kode = String.format("SW-%05d", COUNTER.incrementAndGet());
    }

    private Pesanan() {
    }

    /** Pesanan walk-in di toko: berat sudah ditimbang sehingga langsung menunggu pembayaran. */
    public static Pesanan offline(Customer customer, Layanan layanan, double berat, String tipeAntar,
                                  Alamat alamat) {
        if (customer == null || layanan == null) {
            throw new IllegalArgumentException("Pelanggan dan layanan wajib diisi");
        }
        if (!(berat > 0) || Double.isInfinite(berat)) {
            throw new IllegalArgumentException("Berat harus lebih dari 0");
        }
        if (!AMBIL_SENDIRI.equals(tipeAntar) && !ANTAR_SAJA.equals(tipeAntar)) {
            throw new IllegalArgumentException("Cara pengambilan tidak valid");
        }
        if (alamat == null || !alamat.validasi()) {
            throw new IllegalArgumentException("Alamat antar wajib diisi");
        }
        Pesanan p = new Pesanan();
        p.customer = customer;
        p.layanan = layanan;
        p.berat = berat;
        p.hitungHarga();
        p.tipeAntar = tipeAntar;
        p.alamatPickup = alamat;
        p.jadwal = new JadwalPickup(p.waktuDibuat, null);
        p.sumber = OFFLINE;
        p.dikonfirmasi = true;
        p.status = StatusPesanan.MENUNGGU_PEMBAYARAN;
        p.kode = String.format("SW-%05d", COUNTER.incrementAndGet());
        p.tagihan = new Tagihan(p);
        return p;
    }

    /** Dipakai data demo untuk memundurkan tanggal pesanan. */
    public void aturWaktuDibuat(Date waktu) {
        waktuDibuat = waktu;
        jadwal = new JadwalPickup(waktu, jadwal.getSlot());
    }

    /** Admin menyetujui pesanan baru sekaligus menetapkan jam penjemputan. */
    public void accJadwal(String slot) {
        if (!perluKonfirmasi()) {
            throw new IllegalStateException("Pesanan tidak sedang menunggu konfirmasi");
        }
        boolean valid = false;
        for (String s : JadwalPickup.SLOT) {
            valid = valid || s.equals(slot);
        }
        if (!valid) {
            throw new IllegalArgumentException("Jam penjemputan tidak valid");
        }
        jadwal = new JadwalPickup(jadwal.getTanggal(), slot);
        dikonfirmasi = true;
    }

    public boolean perluKonfirmasi() {
        return !dibatalkan && !dikonfirmasi && status == StatusPesanan.MENUNGGU_PICKUP;
    }

    public boolean isOffline() {
        return OFFLINE.equals(sumber);
    }

    public double hitungHarga() {
        harga = layanan.hitungBiaya(berat);
        return harga;
    }

    public void ubahStatus() {
        if (dibatalkan) {
            throw new IllegalStateException("Pesanan sudah dibatalkan");
        }
        StatusPesanan berikutnya = status.berikutnya();
        if (berikutnya == null) {
            throw new IllegalStateException("Pesanan sudah selesai");
        }
        status = berikutnya;
    }

    public void setBerat(double berat) {
        if (dibatalkan || status != StatusPesanan.MENUNGGU_PICKUP) {
            throw new IllegalStateException("Berat hanya bisa diisi saat pesanan menunggu pickup");
        }
        if (berat <= 0) {
            throw new IllegalArgumentException("Berat harus lebih dari 0");
        }
        this.berat = berat;
    }

    public void batalkan() {
        if (dibatalkan) {
            throw new IllegalStateException("Pesanan sudah dibatalkan");
        }
        if (!bisaDibatalkan()) {
            throw new IllegalStateException("Pesanan yang sudah diproses tidak bisa dibatalkan");
        }
        dibatalkan = true;
    }

    public boolean bisaDibatalkan() {
        return !dibatalkan && status.ordinal() <= StatusPesanan.MENUNGGU_PEMBAYARAN.ordinal();
    }

    public void setTagihan(Tagihan tagihan) {
        if (this.tagihan != null) {
            throw new IllegalStateException("Pesanan sudah memiliki tagihan");
        }
        this.tagihan = tagihan;
    }

    public void tambahTugas(Tugas t) {
        daftarTugas.add(t);
    }

    public boolean punyaTugas(Class<?> jenis) {
        for (Tugas t : daftarTugas) {
            if (jenis.isInstance(t)) {
                return true;
            }
        }
        return false;
    }

    public String getStatusLabel() {
        return dibatalkan ? "dibatalkan" : status.getLabel();
    }

    public String getSumber() { return sumber; }
    public Date getWaktuDibuat() { return waktuDibuat; }
    public String getKode() { return kode; }
    public String getTipeAntar() { return tipeAntar; }
    public double getBerat() { return berat; }
    public double getHarga() { return harga; }
    public StatusPesanan getStatus() { return status; }
    public Customer getCustomer() { return customer; }
    public Layanan getLayanan() { return layanan; }
    public JadwalPickup getJadwal() { return jadwal; }
    public Alamat getAlamatPickup() { return alamatPickup; }
    public Tagihan getTagihan() { return tagihan; }
    public boolean isDibatalkan() { return dibatalkan; }
    public List<Tugas> getDaftarTugas() { return Collections.unmodifiableList(daftarTugas); }
}
