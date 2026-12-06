package profil;

import admin.Laporan;
import admin.LaporanPendapatan;
import admin.LaporanPesanan;
import driver.Tugas;
import driver.TugasAntar;
import driver.TugasJemput;
import java.util.Date;
import java.util.List;
import java.util.Map;
import pembayaran.Pembayaran;
import pembayaran.Tagihan;
import pembayaran.Qris;
import pesanan.Layanan;
import pesanan.Pesanan;
import pesanan.StatusPesanan;

public class Admin extends User {
    private String shift;

    public Admin(int id, String kode, String nama, String email, String password, String phone, String shift) {
        super(id, kode, nama, email, password, phone);
        this.shift = shift;
    }

    @Override
    public String getDashboardUrl() {
        return "/admin/dashboard";
    }

    @Override
    public Map<String, String> getInfoProfil() {
        Map<String, String> info = infoDasar();
        info.put("Shift", shift);
        return info;
    }

    public void konfirmasiPesanan(Pesanan p) {
        if (p.isDibatalkan() || p.getStatus() != StatusPesanan.MENUNGGU_KONFIRMASI) {
            throw new IllegalStateException("Pesanan tidak sedang menunggu konfirmasi");
        }
        if (p.getBerat() <= 0 || p.getHarga() <= 0) {
            throw new IllegalStateException("Berat dan harga belum diisi driver");
        }
        p.setTagihan(new Tagihan(p));
        p.ubahStatus();
    }

    public void accJadwal(Pesanan p, String slot) {
        p.accJadwal(slot);
    }

    public void tugaskanDriver(Pesanan p, Driver d) {
        if (p.isDibatalkan()) {
            throw new IllegalStateException("Pesanan sudah dibatalkan");
        }
        Tugas tugas;
        if (p.getStatus() == StatusPesanan.MENUNGGU_PICKUP) {
            if (p.perluKonfirmasi()) {
                throw new IllegalStateException("ACC pesanan dan atur jamnya terlebih dahulu");
            }
            if (p.punyaTugas(TugasJemput.class)) {
                throw new IllegalStateException("Tugas jemput untuk pesanan ini sudah dibuat");
            }
            tugas = new TugasJemput(p, d);
        } else if (p.getStatus() == StatusPesanan.DIPROSES) {
            if (Pesanan.AMBIL_SENDIRI.equals(p.getTipeAntar())) {
                throw new IllegalStateException("Pesanan ini diambil sendiri di toko");
            }
            if (p.punyaTugas(TugasAntar.class)) {
                throw new IllegalStateException("Tugas antar untuk pesanan ini sudah dibuat");
            }
            tugas = new TugasAntar(p, d);
        } else {
            throw new IllegalStateException("Pesanan belum bisa ditugaskan pada tahap ini");
        }
        d.tambahTugas(tugas);
        p.tambahTugas(tugas);
    }

    public Laporan lihatLaporan(String jenis, String periode, List<Pesanan> semua) {
        Laporan laporan = "pesanan".equalsIgnoreCase(jenis)
                ? new LaporanPesanan(periode, semua)
                : new LaporanPendapatan(periode, semua);
        laporan.generate();
        return laporan;
    }

    public Laporan lihatLaporan(String jenis, String periode, Date acuan, List<Pesanan> semua) {
        Laporan laporan = "pesanan".equalsIgnoreCase(jenis)
                ? new LaporanPesanan(periode, acuan, semua)
                : new LaporanPendapatan(periode, acuan, semua);
        laporan.generate();
        return laporan;
    }

    public Pesanan buatPesananOffline(String nama, String phone, Layanan layanan, double berat,
                                      String tipeAntar, Alamat alamat, Pembayaran bayar) {
        if (nama == null || nama.isBlank()) {
            throw new IllegalArgumentException("Nama pelanggan wajib diisi");
        }
        Customer walkIn = new Customer(0, "OFFLINE", nama.trim(), "", "",
                phone == null ? "" : phone.trim(), alamat);
        Pesanan p = Pesanan.offline(walkIn, layanan, berat, tipeAntar, alamat);
        if (bayar != null) {
            p.getTagihan().bayar(bayar);
        }
        return p;
    }

    public void terimaPembayaranToko(Pesanan p) {
        if (!p.isOffline() || p.getTagihan() == null || !p.getTagihan().bayar(new Qris("SWASH-TOKO"))) {
            throw new IllegalStateException("Pembayaran tidak bisa diterima untuk pesanan ini");
        }
    }

    public void serahkanDiToko(Pesanan p) {
        if (p.isDibatalkan() || !Pesanan.AMBIL_SENDIRI.equals(p.getTipeAntar())
                || p.getStatus() != StatusPesanan.DIPROSES) {
            throw new IllegalStateException("Pesanan belum siap diambil");
        }
        p.ubahStatus();
        p.ubahStatus();
    }

    public Layanan tambahLayanan(String nama, double hargaPerKg) {
        if (nama == null || nama.isBlank()) {
            throw new IllegalArgumentException("Nama layanan wajib diisi");
        }
        if (hargaPerKg <= 0) {
            throw new IllegalArgumentException("Harga per kg harus lebih dari 0");
        }
        return new Layanan(nama.trim(), hargaPerKg);
    }

    public void ubahHargaLayanan(Layanan l, double hargaBaru) {
        if (hargaBaru <= 0) {
            throw new IllegalArgumentException("Harga per kg harus lebih dari 0");
        }
        l.setHargaPerKg(hargaBaru);
    }

    public String getShift() { return shift; }
}
