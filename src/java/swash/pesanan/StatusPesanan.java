package swash.pesanan;

public enum StatusPesanan {
    MENUNGGU_PICKUP("menunggu_pickup", "Menunggu pickup", 0, "bg-warning text-dark"),
    MENUNGGU_KONFIRMASI("menunggu_konfirmasi", "Menunggu konfirmasi admin", 1, "bg-info text-dark"),
    MENUNGGU_PEMBAYARAN("menunggu_pembayaran", "Menunggu pembayaran", 2, "bg-danger"),
    DIPROSES("diproses", "Diproses", 3, "bg-primary"),
    DIANTAR("diantar", "Diantar", 4, "bg-info"),
    SELESAI("selesai", "Selesai", 5, "bg-success"),
    DITOLAK("ditolak", "Ditolak", 0, "bg-secondary");

    private final String kode;
    private final String label;
    private final int step;
    private final String badgeClass;

    StatusPesanan(String kode, String label, int step, String badgeClass) {
        this.kode = kode;
        this.label = label;
        this.step = step;
        this.badgeClass = badgeClass;
    }

    public String getKode() { return kode; }
    public String getLabel() { return label; }
    public int getStep() { return step; }
    public String getBadgeClass() { return badgeClass; }

    public static StatusPesanan fromKode(String kode) {
        if (kode != null) {
            for (StatusPesanan sp : values()) {
                if (sp.kode.equalsIgnoreCase(kode)) {
                    return sp;
                }
            }
        }
        return MENUNGGU_PICKUP;
    }
}
