package swash.pembayaran;

import swash.pesanan.Order;

public interface Pembayaran {

    String getKodeMetode();

    String getNamaMetode();

    boolean validasi(Tagihan tagihan, String sender);

    String getPesanError();

    String proses(Order order);

    static Pembayaran fromMethod(String method) {
        if ("qris".equalsIgnoreCase(method)) {
            return new Qris();
        }
        if ("tunai".equalsIgnoreCase(method)) {
            return new Tunai();
        }
        return new TransferBank();
    }
}
