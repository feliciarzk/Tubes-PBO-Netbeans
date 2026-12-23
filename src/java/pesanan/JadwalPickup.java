package pesanan;

import java.util.Calendar;
import java.util.Date;

public class JadwalPickup {
    public static final String[] SLOT = {"09.00-11.00", "13.00-15.00", "16.00-18.00"};

    private Date tanggal;
    private String slot;

    public JadwalPickup(Date tanggal, String slot) {
        this.tanggal = tanggal;
        this.slot = slot;
    }

    public boolean isTersedia() {
        if (tanggal == null || slot == null) {
            return false;
        }
        boolean slotValid = false;
        for (String s : SLOT) {
            if (s.equals(slot)) {
                slotValid = true;
            }
        }
        return slotValid && !tanggal.before(awalHariIni());
    }

    public void ubahJadwal(Date tanggalBaru, String slotBaru) {
        Date tanggalLama = tanggal;
        String slotLama = slot;
        tanggal = tanggalBaru;
        slot = slotBaru;
        if (!isTersedia()) {
            tanggal = tanggalLama;
            slot = slotLama;
            throw new IllegalArgumentException("Jadwal pickup tidak tersedia");
        }
    }

    private static Date awalHariIni() {
        Calendar c = Calendar.getInstance();
        c.set(Calendar.HOUR_OF_DAY, 0);
        c.set(Calendar.MINUTE, 0);
        c.set(Calendar.SECOND, 0);
        c.set(Calendar.MILLISECOND, 0);
        return c.getTime();
    }

    public Date getTanggal() { return tanggal; }
    public String getSlot() { return slot; }
}
