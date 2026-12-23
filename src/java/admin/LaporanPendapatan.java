package admin;

import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import pesanan.Pesanan;

public class LaporanPendapatan extends Laporan {
    private Map<String, Double> perLayanan = new LinkedHashMap<>();

    public LaporanPendapatan(String periode, List<Pesanan> sumber) {
        super(periode, sumber);
    }

    public LaporanPendapatan(String periode, Date acuan, List<Pesanan> sumber) {
        super(periode, acuan, sumber);
    }

    @Override
    protected boolean termasuk(Pesanan p) {
        return p.getTagihan() != null && p.getTagihan().isLunas();
    }

    @Override
    public void generate() {
        saring();
        perLayanan.clear();
        for (Pesanan p : daftarPesanan) {
            perLayanan.merge(p.getLayanan().getNama(), p.getTagihan().getTotal(), Double::sum);
        }
    }

    public Map<String, Double> getPerLayanan() { return perLayanan; }
}
