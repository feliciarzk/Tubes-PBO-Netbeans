/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pesanan;

/**
 *
 * @author Selvi Alfiana
 */
public class Layanan {

    private String kode;
    private String nama;
    private double hargaPerKg;

    public Layanan(String kode, String nama, double hargaPerKg) {
        if (hargaPerKg <= 0) {
            throw new IllegalArgumentException(
                "Harga per kg harus lebih dari 0!"
            );
        }

        this.kode = kode;
        this.nama = nama;
        this.hargaPerKg = hargaPerKg;
    }

    public double hitungBiaya(double berat) {
        if (berat <= 0) {
            throw new IllegalArgumentException(
                "Berat cucian harus lebih dari 0!"
            );
        }

        return berat * hargaPerKg;
    }

    public String getKode() {
        return kode;
    }

    public String getNama() {
        return nama;
    }

    public double getHargaPerKg() {
        return hargaPerKg;
    }

    public void setNama(String nama) {
        this.nama = nama;
    }

    public void setHargaPerKg(double hargaPerKg) {
        if (hargaPerKg <= 0) {
            throw new IllegalArgumentException(
                "Harga per kg harus lebih dari 0!"
            );
        }

        this.hargaPerKg = hargaPerKg;
    }
}
