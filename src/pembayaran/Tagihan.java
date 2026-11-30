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

import pesanan.Pesanan;
import java.util.Date;
import java.util.ArrayList;
import java.util.List;

public class Tagihan {

    private int id;
    private Pesanan pesanan;
    private double total;
    private String status;
    private Date waktuBayar;

    private String metodePembayaran;
    private String bukti;
    private boolean buktiPdf;
    private String pengirim;
    private String catatan;
    private String alasanPenolakan;
    private List<String> riwayat;

    public Tagihan(int id, Pesanan pesanan, double total) {
        this.id = id;
        this.pesanan = pesanan;
        this.total = total;
        this.status = "waiting";
        this.waktuBayar = null;
        this.metodePembayaran = "";
        this.bukti = "";
        this.buktiPdf = false;
        this.pengirim = "";
        this.catatan = "";
        this.alasanPenolakan = "";
        this.riwayat = new ArrayList<>();
    }

    // Customer memilih metode pembayaran
    public boolean bayar(Pembayaran p) {
        if (p == null || isLunas()) {
            return false;
        }

        if (status.equals("review")) {
            return false;
        }

        if (!p.validasi() || !p.proses(this)) {
            riwayat.add("Pemilihan metode pembayaran gagal");
            return false;
        }

        if (p instanceof TransferBank) {
            metodePembayaran = "transfer";
        } else if (p instanceof Qris) {
            metodePembayaran = "qris";
        }

        riwayat.add("Metode pembayaran dipilih: " + metodePembayaran);
        return true;
    }

    // Customer mengirim bukti pembayaran
    public boolean kirimBukti(String bukti, boolean buktiPdf,
                              String pengirim, String catatan) {

        if (isLunas() || status.equals("review")) {
            return false;
        }

        if (metodePembayaran.isEmpty()
                || bukti == null || bukti.isBlank()) {
            return false;
        }

        this.bukti = bukti;
        this.buktiPdf = buktiPdf;
        this.pengirim = pengirim == null ? "" : pengirim;
        this.catatan = catatan == null ? "" : catatan;
        this.alasanPenolakan = "";
        this.status = "review";

        riwayat.add("Bukti pembayaran dikirim untuk verifikasi");
        return true;
    }

    // Admin menyetujui pembayaran
    public boolean verifikasi() {
        if (!status.equals("review")) {
            return false;
        }

        status = "paid";
        waktuBayar = new Date();

        riwayat.add("Pembayaran diverifikasi dan lunas");
        return true;
    }

    // Admin menolak pembayaran
    public boolean tolak(String alasan) {
        if (!status.equals("review")
                || alasan == null || alasan.isBlank()) {
            return false;
        }

        status = "rejected";
        alasanPenolakan = alasan;

        riwayat.add("Pembayaran ditolak: " + alasan);
        return true;
    }

    public boolean isLunas() {
        return status.equals("paid");
    }

    public List<String> getRiwayat() {
        return new ArrayList<>(riwayat);
    }

    public int getId() {
        return id;
    }

    public Pesanan getPesanan() {
        return pesanan;
    }

    public double getTotal() {
        return total;
    }

    public String getStatus() {
        return status;
    }

    public Date getWaktuBayar() {
        return waktuBayar;
    }

    public String getMetodePembayaran() {
        return metodePembayaran;
    }

    public String getBukti() {
        return bukti;
    }

    public boolean isBuktiPdf() {
        return buktiPdf;
    }

    public String getPengirim() {
        return pengirim;
    }

    public String getCatatan() {
        return catatan;
    }

    public String getAlasanPenolakan() {
        return alasanPenolakan;
    }
}