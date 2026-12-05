package swash.pembayaran;

import swash.pesanan.Order;

public class Qris implements Pembayaran {
    private String pesanError;

    @Override
    public String getKodeMetode() {
        return "qris";
    }

    @Override
    public String getNamaMetode() {
        return "QRIS";
    }

    @Override
    public boolean validasi(Tagihan tagihan, String sender) {
        if (tagihan == null || !tagihan.isValid()) {
            pesanError = "Tagihan pesanan belum tersedia.";
            return false;
        }
        pesanError = null;
        return true;
    }

    @Override
    public String getPesanError() {
        return pesanError;
    }

    @Override
    public String proses(Order order) {
        return "Bukti pembayaran QRIS untuk pesanan " + order.getCode() + " dikirim. Menunggu verifikasi admin.";
    }
}
