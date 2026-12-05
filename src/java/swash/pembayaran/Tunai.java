package swash.pembayaran;

import swash.pesanan.Order;

public class Tunai implements Pembayaran {
    private String pesanError;

    @Override
    public String getKodeMetode() {
        return "tunai";
    }

    @Override
    public String getNamaMetode() {
        return "Tunai";
    }

    @Override
    public boolean validasi(Tagihan tagihan, String sender) {
        if (tagihan == null || !tagihan.isValid()) {
            pesanError = "Total pembayaran tunai tidak valid.";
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
        return "Pembayaran tunai untuk pesanan " + order.getCode() + " diterima di outlet.";
    }
}
