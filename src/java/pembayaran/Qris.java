package pembayaran;

public class Qris implements Pembayaran {
    private String kodeQr;

    public Qris(String kodeQr) {
        this.kodeQr = kodeQr == null ? "" : kodeQr.trim();
    }

    @Override
    public boolean validasi() {
        return !kodeQr.isBlank();
    }

    @Override
    public boolean proses(Tagihan t) {
        return t != null && t.getTotal() > 0;
    }

    @Override
    public String getNama() {
        return "QRIS";
    }

    public String getKodeQr() { return kodeQr; }
}
