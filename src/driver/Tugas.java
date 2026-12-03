/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package driver;

import pesanan.Pesanan;
import profil.Driver;

/**
 *
 * @author LENOVO
 */
public abstract class Tugas {

    // Atribut
    protected int id;
    protected String waktu;
    protected String status;
    protected Pesanan pesanan;
    protected Driver driver;

    // Constructor
    public Tugas(int id, String waktu, Pesanan pesanan,
                 Driver driver) {

        if (pesanan == null || driver == null) {
            throw new IllegalArgumentException(
                "Pesanan dan driver tidak boleh kosong!"
            );
        }

        this.id = id;
        this.waktu = waktu;
        this.pesanan = pesanan;
        this.driver = driver;
        this.status = "Menunggu";
    }

    // Abstract method
    public abstract void jalankan();

    // Memperbarui status tugas
    public void updateStatus() {

        if (status.equals("Menunggu")) {
            status = "Dalam Proses";
        } else if (status.equals("Dalam Proses")) {
            status = "Selesai";
        }
    }

    // Menampilkan detail tugas
    public String getDetail() {
        return "ID Tugas     : " + id
                + "\nKode Pesanan : " + pesanan.getKode()
                + "\nNama Driver  : " + driver.getNama()
                + "\nWaktu        : " + waktu
                + "\nStatus Tugas : " + status;
    }

    // Getter
    public int getId() {
        return id;
    }

    public String getWaktu() {
        return waktu;
    }

    public String getStatus() {
        return status;
    }

    public Pesanan getPesanan() {
        return pesanan;
    }

    public Driver getDriver() {
        return driver;
    }
}
