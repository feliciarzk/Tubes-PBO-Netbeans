/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package driver;

import pesanan.Pesanan;
import pesanan.StatusPesanan;
import profil.Driver;

/**
 *
 * @author LENOVO
 */
public class TugasJemput extends Tugas {

    // Atribut
    private double beratTimbang;

    // Constructor
    public TugasJemput(int id, String waktu,
                       Pesanan pesanan, Driver driver) {

        super(id, waktu, pesanan, driver);
        this.beratTimbang = 0;
    }

    // Menjalankan tugas penjemputan
    @Override
    public void jalankan() {

        if (pesanan.isDibatalkan()) {
            throw new IllegalStateException(
                "Pesanan sudah dibatalkan!"
            );
        }

        if (pesanan.getStatus() != StatusPesanan.MENUNGGU_PICKUP) {
            throw new IllegalStateException(
                "Pesanan tidak dalam status menunggu pickup!"
            );
        }

        if (!status.equals("Menunggu")) {
            throw new IllegalStateException(
                "Tugas penjemputan sudah dimulai!"
            );
        }

        updateStatus();

        System.out.println("Driver mulai menjemput cucian.");
    }

    // Menginput berat hasil penimbangan
    public void inputBerat(double berat) {

        if (!status.equals("Dalam Proses")) {
            throw new IllegalStateException(
                "Tugas penjemputan belum dimulai atau sudah selesai!"
            );
        }

        if (!Double.isFinite(berat) || berat <= 0) {
            throw new IllegalArgumentException(
                "Berat cucian harus lebih dari 0!"
            );
        }

        pesanan.setBerat(berat);
        pesanan.hitungHarga();

        this.beratTimbang = berat;

        updateStatus();

        System.out.println("Berat cucian: " + beratTimbang + " kg");
        System.out.println("Total harga: Rp" + pesanan.getHarga());
        System.out.println("Tugas penjemputan selesai.");
    }

    // Getter
    public double getBeratTimbang() {
        return beratTimbang;
    }
}
