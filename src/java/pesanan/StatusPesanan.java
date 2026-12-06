package pesanan;

public enum StatusPesanan {
    MENUNGGU_PICKUP("menunggu pickup"),
    MENUNGGU_KONFIRMASI("menunggu konfirmasi"),
    MENUNGGU_PEMBAYARAN("menunggu pembayaran"),
    DIPROSES("diproses"),
    DIANTAR("diantar"),
    SELESAI("selesai");

    private final String label;

    StatusPesanan(String label) {
        this.label = label;
    }

    public String getLabel() {
        return label;
    }

    public StatusPesanan berikutnya() {
        StatusPesanan[] semua = values();
        return ordinal() + 1 < semua.length ? semua[ordinal() + 1] : null;
    }
}
