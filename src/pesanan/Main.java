/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pesanan;

import profil.Admin;
import profil.Customer;
import profil.Alamat;
import java.util.Calendar;
import java.util.Date;

/**
 *
 * @author Selvi Alfiana
 */
public class Main {

    public static void main(String[] args) {

        Alamat alamat = new Alamat(
            "Jl. Ketintang No. 10",
            "Surabaya"
        );

        Customer customer = new Customer(
            "Selvi Alfiana",
            "selvi@gmail.com",
            "123456",
            "081234567890",
            alamat
        );

        Layanan layanan = new Layanan(
            "LY-001",
            "Reguler",
            7000
        );

        Calendar kalender = Calendar.getInstance();
        kalender.add(Calendar.DAY_OF_MONTH, 1);

        Date tanggalPickup = kalender.getTime();

        JadwalPickup jadwal = new JadwalPickup(
            tanggalPickup,
            "08.00 - 10.00"
        );

        Pesanan pesanan = new Pesanan(
            customer,
            layanan,
            jadwal,
            alamat,
            "Antar-Jemput"
        );

        System.out.println("====================================");
        System.out.println("        SWASH LAUNDRY SERVICE");
        System.out.println("====================================");

        System.out.println("Kode Pesanan : " + pesanan.getKode());
        System.out.println("Customer     : " + customer.getNama());
        System.out.println("Layanan      : " + layanan.getNama());
        System.out.println("Tipe Antar   : " + pesanan.getTipeAntar());
        System.out.println("Slot Pickup  : " + jadwal.getSlot());
        System.out.println("Status       : " + pesanan.getStatus().getLabel());


        System.out.println("\n=== UBAH JADWAL PICKUP ===");

        Calendar jadwalBaru = Calendar.getInstance();
        jadwalBaru.add(Calendar.DAY_OF_MONTH, 2);

        pesanan.ubahJadwalPickup(
            jadwalBaru.getTime(),
            "13.00 - 15.00"
        );

        System.out.println("Jadwal Baru  : " + jadwal.getSlot());

        
        System.out.println("\n=== INPUT BERAT CUCIAN ===");

        pesanan.setBerat(3.0);

        System.out.println("Berat Cucian : " + pesanan.getBerat() + " kg");


        System.out.println("\n=== PERHITUNGAN HARGA ===");

        double totalHarga = pesanan.hitungHarga();

        System.out.println("Harga / Kg   : Rp" + layanan.getHargaPerKg());
        System.out.println("Total Harga  : Rp" + totalHarga);
        System.out.println("Status       : " + pesanan.getStatus().getLabel());


        Admin admin = new Admin(
            "Rina",
            "rina@swash.test",
            "admin123",
            "081234567801",
            "Pagi"
        );

        System.out.println("\n=== KONFIRMASI ADMIN ===");

        pesanan.ubahStatus(StatusPesanan.MENUNGGU_PEMBAYARAN);

        System.out.println("Admin        : " + admin.getNama());
        System.out.println("Status Baru  : " + pesanan.getStatus().getLabel());


        System.out.println("\n=== PEMBATALAN PESANAN ===");

        Calendar kalenderKedua = Calendar.getInstance();
        kalenderKedua.add(Calendar.DAY_OF_MONTH, 3);

        JadwalPickup jadwalKedua = new JadwalPickup(
            kalenderKedua.getTime(),
            "10.00 - 12.00"
        );

        Pesanan pesananKedua = new Pesanan(
            customer,
            layanan,
            jadwalKedua,
            alamat,
            "Antar-Jemput"
        );

        System.out.println("Kode Pesanan : " + pesananKedua.getKode());

        pesananKedua.batalkan();

        System.out.println("Dibatalkan   : " + pesananKedua.isDibatalkan());


        System.out.println("\n====================================");
        System.out.println("          PENGUJIAN SELESAI");
        System.out.println("====================================");
    }
}
