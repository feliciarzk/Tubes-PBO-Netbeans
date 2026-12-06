package pembayaran;

public interface Pembayaran {
    boolean proses(Tagihan t);

    boolean validasi();

    default String getNama() {
        return getClass().getSimpleName();
    }
}
