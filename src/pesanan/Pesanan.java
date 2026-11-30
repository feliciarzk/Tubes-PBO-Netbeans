/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pesanan;

import profil.Customer;
import profil.Alamat;

/**
 *
 * @author Selvi Alfiana
 */
public class Pesanan {

    private static int urutan = 0;

    private String kode;
    private String tipeAntar;
    private double berat;
    private double harga;
    private StatusPesanan status;
    private Customer customer;
    private Layanan layanan;
    private JadwalPickup jadwal;
    private Alamat alamatPickup;
    private boolean dibatalkan;

    public Pesanan(Customer customer, Layanan layanan,
                   JadwalPickup jadwal, Alamat alamatPickup,
                   String tipeAntar) {

        if (customer == null) {
            throw new IllegalArgumentException(
                "Customer tidak boleh kosong!"
            );
        }

        if (layanan == null) {
            throw new IllegalArgumentException(
                "Layanan harus dipilih!"
            );
        }

        if (jadwal == null || !jadwal.isTersedia()) {
            throw new IllegalArgumentException(
                "Jadwal pickup tidak tersedia!"
            );
        }

        if (alamatPickup == null || !alamatPickup.validasi()) {
            throw new IllegalArgumentException(
                "Alamat pickup tidak valid!"
            );
        }

        if (!"Antar-Jemput".equalsIgnoreCase(tipeAntar)
                && !"Antar Saja".equalsIgnoreCase(tipeAntar)) {
            throw new IllegalArgumentException(
                "Tipe antar tidak valid!"
            );
        }

        this.kode = String.format("PS-%03d", ++urutan);
        this.customer = customer;
        this.layanan = layanan;
        this.jadwal = jadwal;
        this.alamatPickup = alamatPickup;
        this.tipeAntar = tipeAntar;
        this.berat = 0;
        this.harga = 0;
        this.status = StatusPesanan.MENUNGGU_PICKUP;
        this.dibatalkan = false;
    }

    public void setBerat(double berat) {

        if (dibatalkan) {
            throw new IllegalStateException(
                "Pesanan sudah dibatalkan!"
            );
        }

        if (status != StatusPesanan.MENUNGGU_PICKUP) {
            throw new IllegalStateException(
                "Berat hanya dapat diinput saat menunggu pickup!"
            );
        }

        if (berat <= 0) {
            throw new IllegalArgumentException(
                "Berat harus lebih dari 0!"
            );
        }

        this.berat = berat;
    }

    public double hitungHarga() {

        if (dibatalkan) {
            throw new IllegalStateException(
                "Pesanan sudah dibatalkan!"
            );
        }

        if (status != StatusPesanan.MENUNGGU_PICKUP) {
            throw new IllegalStateException(
                "Harga sudah dihitung atau pesanan tidak valid!"
            );
        }

        if (berat <= 0) {
            throw new IllegalStateException(
                "Berat cucian belum diinput!"
            );
        }

        this.harga = layanan.hitungBiaya(berat);

        this.status = StatusPesanan.MENUNGGU_KONFIRMASI;

        return harga;
    }

    public void ubahStatus(StatusPesanan statusBaru) {

        if (dibatalkan) {
            throw new IllegalStateException(
                "Pesanan sudah dibatalkan!"
            );
        }

        if (statusBaru == null) {
            throw new IllegalArgumentException(
                "Status baru tidak boleh kosong!"
            );
        }

        if (statusBaru.ordinal() != status.ordinal() + 1) {
            throw new IllegalArgumentException(
                "Status harus berubah secara berurutan!"
            );
        }

        this.status = statusBaru;
    }

    public void ubahJadwalPickup(java.util.Date tanggal, String slot) {

        if (dibatalkan) {
            throw new IllegalStateException(
                "Pesanan sudah dibatalkan!"
            );
        }

        if (status != StatusPesanan.MENUNGGU_PICKUP) {
            throw new IllegalStateException(
                "Jadwal hanya dapat diubah saat menunggu pickup!"
            );
        }

        jadwal.ubahJadwal(tanggal, slot);
    }

    public void batalkan() {

        if (dibatalkan) {
            throw new IllegalStateException(
                "Pesanan sudah dibatalkan!"
            );
        }

        if (status != StatusPesanan.MENUNGGU_PICKUP
                && status != StatusPesanan.MENUNGGU_KONFIRMASI) {

            throw new IllegalStateException(
                "Pesanan tidak dapat dibatalkan karena sudah masuk tahap pembayaran atau proses!"
            );
        }

        this.dibatalkan = true;
    }

    public String getKode() {
        return kode;
    }

    public String getTipeAntar() {
        return tipeAntar;
    }

    public double getBerat() {
        return berat;
    }

    public double getHarga() {
        return harga;
    }

    public StatusPesanan getStatus() {
        return status;
    }

    public Customer getCustomer() {
        return customer;
    }

    public Layanan getLayanan() {
        return layanan;
    }

    public JadwalPickup getJadwal() {
        return jadwal;
    }

    public Alamat getAlamatPickup() {
        return alamatPickup;
    }

    public boolean isDibatalkan() {
        return dibatalkan;
    }
}
