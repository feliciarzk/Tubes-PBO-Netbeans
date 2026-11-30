/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pembayaran;

/**
 *
 * @author LOQ
 */
package pembayaran;

public class Main {
    public static void main(String[] args) {

        // Membuat tagihan
        Tagihan tagihan = new Tagihan(1, null, 50000);

        System.out.println("=== SWASH LAUNDRY ===");
        System.out.println("ID Tagihan: " + tagihan.getId());
        System.out.println("Total: Rp" + tagihan.getTotal());
        System.out.println("Status: " + tagihan.getStatus());

        // Customer memilih transfer bank
        Pembayaran transfer = new TransferBank(
            "1234567890",
            "BCA"
        );

        boolean pilih = tagihan.bayar(transfer);
        System.out.println("\nMetode transfer dipilih: " + pilih);

        // Customer mengirim bukti pembayaran
        boolean kirim = tagihan.kirimBukti(
            "bukti-transfer.jpg",
            false,
            "Shofie",
            "Transfer dari rekening pribadi"
        );

        System.out.println("Bukti dikirim: " + kirim);
        System.out.println("Status: " + tagihan.getStatus());

        // Admin memverifikasi pembayaran
        boolean verifikasi = tagihan.verifikasi();

        System.out.println("\n=== VERIFIKASI ADMIN ===");
        System.out.println("Verifikasi berhasil: " + verifikasi);
        System.out.println("Status: " + tagihan.getStatus());
        System.out.println("Lunas: " + tagihan.isLunas());
        System.out.println("Waktu bayar: " + tagihan.getWaktuBayar());

        // Membuat tagihan kedua untuk simulasi QRIS
        Tagihan tagihan2 = new Tagihan(2, null, 75000);

        Pembayaran qris = new Qris("QR-SWASH-002");

        boolean pilihQris = tagihan2.bayar(qris);

        boolean kirimQris = tagihan2.kirimBukti(
            "bukti-qris.png",
            false,
            "",
            "Pembayaran melalui QRIS"
        );

        System.out.println("\n=== PEMBAYARAN QRIS ===");
        System.out.println("Metode dipilih: " + pilihQris);
        System.out.println("Bukti dikirim: " + kirimQris);
        System.out.println("Status: " + tagihan2.getStatus());

        // Admin menolak pembayaran
        boolean ditolak = tagihan2.tolak(
            "Bukti pembayaran tidak sesuai"
        );

        System.out.println("\n=== PENOLAKAN ADMIN ===");
        System.out.println("Berhasil ditolak: " + ditolak);
        System.out.println("Status: " + tagihan2.getStatus());
        System.out.println("Alasan: " + tagihan2.getAlasanPenolakan());

        // Customer mengirim ulang bukti
        boolean kirimUlang = tagihan2.kirimBukti(
            "bukti-qris-baru.png",
            false,
            "",
            "Bukti pembayaran diperbarui"
        );

        System.out.println("\n=== KIRIM ULANG BUKTI ===");
        System.out.println("Berhasil kirim ulang: " + kirimUlang);
        System.out.println("Status: " + tagihan2.getStatus());

        // Riwayat tagihan pertama
        System.out.println("\n=== RIWAYAT TAGIHAN 1 ===");
        for (String riwayat : tagihan.getRiwayat()) {
            System.out.println(riwayat);
        }

        // Riwayat tagihan kedua
        System.out.println("\n=== RIWAYAT TAGIHAN 2 ===");
        for (String riwayat : tagihan2.getRiwayat()) {
            System.out.println(riwayat);
        }
    }
}