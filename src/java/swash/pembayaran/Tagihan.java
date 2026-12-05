package swash.pembayaran;

import swash.config.SwashConfig;
import swash.pesanan.Order;

public class Tagihan {
    private final String kodePesanan;
    private final int nominal;
    private final boolean lunas;

    public Tagihan(Order order) {
        this.kodePesanan = order != null ? order.getCode() : "-";
        this.nominal = (order != null && order.getPrice() != null) ? order.getPrice() : 0;
        this.lunas = order != null && "paid".equals(order.getPaymentState());
    }

    public String getKodePesanan() { return kodePesanan; }
    public int getNominal() { return nominal; }
    public boolean isLunas() { return lunas; }
    public boolean isValid() { return nominal > 0; }
    public String getNominalFormatted() { return nominal > 0 ? SwashConfig.formatRupiah(nominal) : "-"; }
}
