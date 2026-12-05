package swash.pesanan;

public class JadwalPickup {
    private final String tanggal;
    private final String slotWaktu;

    public JadwalPickup(String tanggal, String slotWaktu) {
        this.tanggal = tanggal != null ? tanggal.trim() : "";
        this.slotWaktu = slotWaktu != null ? slotWaktu.trim() : "";
    }

    public String getTanggal() { return tanggal; }
    public String getSlotWaktu() { return slotWaktu; }

    public boolean isTersedia() {
        return !tanggal.isEmpty() && !slotWaktu.isEmpty();
    }

    public String getLabelJadwal() {
        if (!isTersedia()) return "-";
        return tanggal + ", " + slotWaktu + " WIB";
    }
}
