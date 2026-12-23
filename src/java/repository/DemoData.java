package repository;

import driver.Tugas;
import driver.TugasAntar;
import driver.TugasJemput;
import java.util.Date;
import java.util.List;
import pembayaran.Pembayaran;
import pembayaran.Qris;
import pembayaran.TransferBank;
import pesanan.JadwalPickup;
import pesanan.Pesanan;
import profil.Admin;
import profil.Alamat;
import profil.Customer;
import profil.Driver;

/** Data contoh supaya semua halaman langsung ada isinya saat aplikasi dijalankan. */
class DemoData {
    private static final long JAM = 60L * 60 * 1000;
    private static final int CUCI_SETRIKA = 0, CUCI_KERING = 1, SETRIKA = 2;

    static void isi(List<Pesanan> daftar) {
        Customer c = (Customer) UserRepository.findByKode("PL-001");
        Admin admin = (Admin) UserRepository.findByKode("AD-001");
        Driver bagas = (Driver) UserRepository.findByKode("DR-001");
        Driver dimas = (Driver) UserRepository.findByKode("DR-002");
        bagas.updateLokasi(-7.3180, 112.7220);
        dimas.updateLokasi(-7.2780, 112.7580);
        Pembayaran bank = new TransferBank("1234567890", "BCA");
        Pembayaran qris = new Qris("SWASH-DEMO");

        // SW-00001: baru masuk, menunggu ACC admin
        daftar.add(online(c, CUCI_SETRIKA, 1));

        // SW-00002: menunggu dibayar
        Pesanan p = online(c, CUCI_KERING, 30);
        timbang(admin, bagas, p, 5);
        daftar.add(p);

        // SW-00003: sedang diantar
        p = online(c, CUCI_SETRIKA, 52);
        timbang(admin, bagas, p, 4.5);
        bayar(p, qris, 26);
        antar(admin, bagas, p, false);
        daftar.add(p);

        // SW-00004 dan SW-00005: selesai
        daftar.add(selesai(admin, bagas, online(c, CUCI_SETRIKA, 96), 4.5, qris, 80));
        daftar.add(selesai(admin, dimas, online(c, CUCI_SETRIKA, 240), 3, bank, 220));

        // SW-00006 dan SW-00007: pesanan offline
        p = offline(admin, "Budi (contoh)", SETRIKA, 3, qris, 48);
        admin.serahkanDiToko(p);
        daftar.add(p);
        daftar.add(offline(admin, "Sari (contoh)", CUCI_SETRIKA, 2.5, bank, 1));

        // SW-00008: driver sedang menuju lokasi jemput
        p = online(c, SETRIKA, 3);
        admin.accJadwal(p, p.getJadwal().getSlot());
        admin.tugaskanDriver(p, dimas);
        terakhir(p).jalankan();
        daftar.add(p);

        // SW-00009: menunggu dibayar
        p = online(c, CUCI_SETRIKA, 20);
        timbang(admin, dimas, p, 5);
        daftar.add(p);

        // SW-00010: sedang diproses
        p = online(c, CUCI_SETRIKA, 5);
        timbang(admin, bagas, p, 2);
        bayar(p, bank, 2);
        daftar.add(p);

        // pelanggan lain supaya antrian admin ada isinya
        Customer nadia = contoh("Nadia A.", "Jl. Contoh No. 12");
        Customer rafi = contoh("Rafi F.", "Jl. Contoh No. 3");
        Customer dina = contoh("Dina P.", "Jl. Contoh No. 7");

        // berat sudah diisi driver, menunggu verifikasi admin
        p = online(rafi, SETRIKA, 6);
        admin.accJadwal(p, p.getJadwal().getSlot());
        admin.tugaskanDriver(p, bagas);
        TugasJemput jemput = (TugasJemput) terakhir(p);
        jemput.jalankan();
        jemput.inputBerat(4);
        daftar.add(p);

        // sudah di-ACC, menunggu driver
        p = online(nadia, CUCI_SETRIKA, 2);
        admin.accJadwal(p, p.getJadwal().getSlot());
        daftar.add(p);

        // sudah ditugaskan, menunggu konfirmasi driver
        p = online(dina, CUCI_KERING, 2);
        admin.accJadwal(p, p.getJadwal().getSlot());
        admin.tugaskanDriver(p, bagas);
        daftar.add(p);

        // riwayat lama untuk grafik dan laporan mingguan, bulanan, tahunan
        int[] hariLalu = {1, 1, 2, 3, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 16, 20, 23, 27, 31, 35, 40, 47, 53, 64, 120};
        for (int i = 0; i < hariLalu.length; i++) {
            p = offline(admin, "Pelanggan toko " + (i + 1) + " (contoh)", i % 3, 2 + (i * 7) % 5,
                    i % 2 == 0 ? bank : qris, hariLalu[i] * 24);
            admin.serahkanDiToko(p);
            daftar.add(p);
        }
    }

    private static Customer contoh(String nama, String jalan) {
        return new Customer(0, "CONTOH", nama, "", "", "", new Alamat(jalan, "Surabaya"));
    }

    private static Date lalu(long jam) {
        return new Date(System.currentTimeMillis() - jam * JAM);
    }

    private static Pesanan online(Customer c, int layanan, int jamLalu) {
        Pesanan p = new Pesanan(c, LayananRepository.findAll().get(layanan),
                new JadwalPickup(new Date(), JadwalPickup.SLOT[jamLalu % JadwalPickup.SLOT.length]),
                c.getAlamatProfil(), Pesanan.ANTAR_JEMPUT);
        p.aturWaktuDibuat(lalu(jamLalu));
        return p;
    }

    private static Pesanan offline(Admin admin, String nama, int layanan, double berat, Pembayaran bayar,
                                   int jamLalu) {
        Pesanan p = admin.buatPesananOffline(nama, "", LayananRepository.findAll().get(layanan), berat,
                Pesanan.AMBIL_SENDIRI, new Alamat("Ambil di toko", "SWASH"), bayar);
        p.aturWaktuDibuat(lalu(jamLalu));
        p.getTagihan().aturWaktuBayar(lalu(jamLalu));
        return p;
    }

    private static Tugas terakhir(Pesanan p) {
        return p.getDaftarTugas().get(p.getDaftarTugas().size() - 1);
    }

    private static void timbang(Admin admin, Driver d, Pesanan p, double berat) {
        admin.accJadwal(p, p.getJadwal().getSlot());
        admin.tugaskanDriver(p, d);
        TugasJemput t = (TugasJemput) terakhir(p);
        t.jalankan();
        t.inputBerat(berat);
        admin.konfirmasiPesanan(p);
    }

    private static void bayar(Pesanan p, Pembayaran cara, int jamLalu) {
        p.getTagihan().bayar(cara);
        p.getTagihan().aturWaktuBayar(lalu(jamLalu));
    }

    private static void antar(Admin admin, Driver d, Pesanan p, boolean sampai) {
        admin.tugaskanDriver(p, d);
        TugasAntar t = (TugasAntar) terakhir(p);
        t.jalankan();
        if (sampai) {
            t.konfirmasiTerima();
        }
    }

    private static Pesanan selesai(Admin admin, Driver d, Pesanan p, double berat, Pembayaran cara,
                                   int jamLalu) {
        timbang(admin, d, p, berat);
        bayar(p, cara, jamLalu);
        antar(admin, d, p, true);
        return p;
    }
}
