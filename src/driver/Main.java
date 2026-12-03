/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package driver;

import profil.Driver;
import profil.Customer;
import profil.Alamat;
import pesanan.Pesanan;
import pesanan.Layanan;
import pesanan.JadwalPickup;
import pesanan.StatusPesanan;
import java.util.Calendar;

/**
 *
 * @author LENOVO
 */
public class Main {

    public static void main(String[] args) {

        System.out.println("====================================");
        System.out.println("        SWASH LAUNDRY SERVICE");
        System.out.println("          FITUR TUGAS DRIVER");
        System.out.println("====================================");

        // Membuat objek Driver
        Driver driver = new Driver(
            "Zainul",
            "zainul@swash.com",
            "123456",
            "081234567890",
            "Honda Vario",
            "L 1234 AB"
        );

        // Membuat objek Alamat
        Alamat alamat = new Alamat(
            "Jl. Ketintang No. 10",
            "Surabaya"
        );

        // Membuat objek Customer
        Customer customer = new Customer(
            "Andi",
            "andi@gmail.com",
            "123456",
            "081234567891",
            alamat
        );

        // Membuat objek Layanan
        Layanan layanan = new Layanan(
            "LY-001",
            "Reguler",
            7000
        );

        // Membuat jadwal pickup
        Calendar kalender = Calendar.getInstance();
        kalender.add(Calendar.DAY_OF_MONTH, 1);

        JadwalPickup jadwal = new JadwalPickup(
            kalender.getTime(),
            "08.00 - 10.00"
        );

        // Membuat objek Pesanan
        Pesanan pesanan = new Pesanan(
            customer,
            layanan,
            jadwal,
            alamat,
            "Antar-Jemput"
        );

        // Informasi driver
        System.out.println("\n=== PROFIL DRIVER ===");
        System.out.println("Kode      : " + driver.getKode());
        System.out.println("Nama      : " + driver.getNama());
        System.out.println("Kendaraan : " + driver.getKendaraan());
        System.out.println("Plat      : " + driver.getPlat());

        // Pengujian tugas penjemputan
        System.out.println("\n=== TUGAS PENJEMPUTAN ===");

        TugasJemput jemput = new TugasJemput(
            1,
            "08.00",
            pesanan,
            driver
        );

        System.out.println(jemput.getDetail());

        // Polymorphism
        Tugas tugasPertama = jemput;
        tugasPertama.jalankan();

        jemput.inputBerat(3.0);

        System.out.println("Status tugas   : " + jemput.getStatus());
        System.out.println("Status pesanan : "
                + pesanan.getStatus().getLabel());

        // Simulasi konfirmasi Admin
        System.out.println("\n=== SIMULASI KONFIRMASI ADMIN ===");

        pesanan.ubahStatus(
            StatusPesanan.MENUNGGU_PEMBAYARAN
        );

        System.out.println("Status pesanan : "
                + pesanan.getStatus().getLabel());

        // Simulasi pembayaran Customer
        System.out.println("\n=== SIMULASI PEMBAYARAN ===");

        pesanan.ubahStatus(StatusPesanan.DIPROSES);

        System.out.println("Status pesanan : "
                + pesanan.getStatus().getLabel());

        // Pengujian tugas pengantaran
        System.out.println("\n=== TUGAS PENGANTARAN ===");

        TugasAntar antar = new TugasAntar(
            2,
            "15.00",
            pesanan,
            driver,
            customer.getNama()
        );

        System.out.println(antar.getDetail());

        // Polymorphism
        Tugas tugasKedua = antar;
        tugasKedua.jalankan();

        antar.konfirmasiTerima();

        System.out.println("Status tugas   : " + antar.getStatus());
        System.out.println("Status pesanan : "
                + pesanan.getStatus().getLabel());

        // Pengujian lokasi
        System.out.println("\n=== LOKASI DRIVER ===");

        Lokasi lokasiDriver = new Lokasi(
            -7.3200,
            112.7300
        );

        Lokasi lokasiTujuan = new Lokasi(
            -7.3100,
            112.7400
        );

        System.out.println("Latitude  : " + lokasiDriver.getLat());
        System.out.println("Longitude : " + lokasiDriver.getLng());

        System.out.printf(
            "Jarak ke tujuan : %.2f km%n",
            lokasiDriver.hitungJarak(lokasiTujuan)
        );

        // Memperbarui lokasi driver
        lokasiDriver.update(-7.3150, 112.7350);

        System.out.println("\n=== UPDATE LOKASI DRIVER ===");
        System.out.println("Latitude  : " + lokasiDriver.getLat());
        System.out.println("Longitude : " + lokasiDriver.getLng());
        System.out.println("Waktu update : "
                + lokasiDriver.getUpdatedAt());

        System.out.printf(
            "Jarak terbaru : %.2f km%n",
            lokasiDriver.hitungJarak(lokasiTujuan)
        );

        System.out.println("\n====================================");
        System.out.println("          PENGUJIAN SELESAI");
        System.out.println("====================================");
    }
}