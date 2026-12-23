package admin;

import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.Date;
import java.util.List;
import pesanan.Pesanan;

/** Laporan dengan periode "hari", "minggu", "bulan", "tahun", atau "semua" di sekitar tanggal acuan. */
public abstract class Laporan {
    protected String periode;
    protected Date acuan;
    protected List<Pesanan> daftarPesanan = new ArrayList<>();
    private List<Pesanan> sumber;

    public Laporan(String periode, List<Pesanan> sumber) {
        this(periode, new Date(), sumber);
    }

    public Laporan(String periode, Date acuan, List<Pesanan> sumber) {
        this.periode = periode == null || periode.isBlank() ? "semua" : periode.trim();
        this.acuan = acuan == null ? new Date() : acuan;
        this.sumber = sumber;
    }

    protected void saring() {
        daftarPesanan.clear();
        Date[] r = rentang();
        for (Pesanan p : sumber) {
            Date d = p.getWaktuDibuat();
            if (r != null && (d.before(r[0]) || !d.before(r[1]))) {
                continue;
            }
            if (termasuk(p)) {
                daftarPesanan.add(p);
            }
        }
    }

    /** Awal (termasuk) dan akhir (tidak termasuk) periode, null untuk semua. */
    public Date[] rentang() {
        Calendar c = Calendar.getInstance();
        c.setTime(acuan);
        c.set(Calendar.HOUR_OF_DAY, 0);
        c.set(Calendar.MINUTE, 0);
        c.set(Calendar.SECOND, 0);
        c.set(Calendar.MILLISECOND, 0);
        int satuan;
        switch (periode) {
            case "hari":
                satuan = Calendar.DATE;
                break;
            case "minggu":
                // minggu dimulai hari Senin
                c.add(Calendar.DATE, -((c.get(Calendar.DAY_OF_WEEK) + 5) % 7));
                satuan = Calendar.WEEK_OF_YEAR;
                break;
            case "bulan":
                c.set(Calendar.DAY_OF_MONTH, 1);
                satuan = Calendar.MONTH;
                break;
            case "tahun":
                c.set(Calendar.DAY_OF_YEAR, 1);
                satuan = Calendar.YEAR;
                break;
            default:
                return null;
        }
        Date awal = c.getTime();
        c.add(satuan, 1);
        return new Date[]{awal, c.getTime()};
    }

    protected abstract boolean termasuk(Pesanan p);

    public abstract void generate();

    /** Total tagihan yang sudah lunas. */
    public double hitungPendapatan() {
        double total = 0;
        for (Pesanan p : daftarPesanan) {
            if (p.getTagihan() != null && p.getTagihan().isLunas()) {
                total += p.getTagihan().getTotal();
            }
        }
        return total;
    }

    public int hitungJumlahPesanan() {
        return daftarPesanan.size();
    }

    public String getPeriode() { return periode; }
    public List<Pesanan> getDaftarPesanan() { return Collections.unmodifiableList(daftarPesanan); }
}
