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
public class TugasAntar extends Tugas {

    // Atribut
    private String penerima;

    // Constructor
    public TugasAntar(int id, String waktu,
                      Pesanan pesanan, Driver driver,
                      String penerima) {

        super(id, waktu, pesanan, driver);
        this.penerima = penerima;
    }

    // Menjalankan tugas pengantaran
    @Override
    public void jalankan() {

        if (pesanan.isDibatalkan()) {
            throw new IllegalStateException(
                "Pesanan sudah dibatalkan!"
            );
        }

        if (pesanan.getStatus() != StatusPesanan.DIPROSES) {
            throw new IllegalStateException(
                "Pesanan belum siap diantar!"
            );
        }

        if (!status.equals("Menunggu")) {
            throw new IllegalStateException(
                "Tugas pengantaran sudah dimulai!"
            );
        }

        pesanan.ubahStatus(StatusPesanan.DIANTAR);
        updateStatus();

        System.out.println("Driver mulai mengantar cucian.");
    }

    // Konfirmasi cucian telah diterima
    public void konfirmasiTerima() {

        if (!status.equals("Dalam Proses")) {
            throw new IllegalStateException(
                "Tugas pengantaran belum dimulai atau sudah selesai!"
            );
        }

        if (pesanan.getStatus() != StatusPesanan.DIANTAR) {
            throw new IllegalStateException(
                "Pesanan tidak dalam status diantar!"
            );
        }

        if (penerima == null || penerima.isBlank()) {
            throw new IllegalArgumentException(
                "Nama penerima tidak boleh kosong!"
            );
        }

        pesanan.ubahStatus(StatusPesanan.SELESAI);
        updateStatus();

        System.out.println("Cucian diterima oleh: " + penerima);
        System.out.println("Tugas pengantaran selesai.");
    }

    // Getter
    public String getPenerima() {
        return penerima;
    }
}
