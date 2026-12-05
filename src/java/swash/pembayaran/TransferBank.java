package swash.pembayaran;

import swash.pesanan.Order;

public class TransferBank implements Pembayaran {
    private String pesanError;

    @Override
    public String getKodeMetode() {
        return "transfer";
    }

    @Override
    public String getNamaMetode() {
        return "Transfer bank";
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
        return "Bukti transfer bank untuk pesanan " + order.getCode() + " dikirim. Menunggu verifikasi admin.";
    }
}
