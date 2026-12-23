package admin;

import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import pesanan.Pesanan;

public class LaporanPesanan extends Laporan {
    private Map<String, Integer> perTipeAntar = new LinkedHashMap<>();

    public LaporanPesanan(String periode, List<Pesanan> sumber) {
        super(periode, sumber);
    }

    public LaporanPesanan(String periode, Date acuan, List<Pesanan> sumber) {
        super(periode, acuan, sumber);
    }

    @Override
    protected boolean termasuk(Pesanan p) {
        return true;
    }

    @Override
    public void generate() {
        saring();
        perTipeAntar.clear();
        for (Pesanan p : daftarPesanan) {
            perTipeAntar.merge(p.getTipeAntar(), 1, Integer::sum);
        }
    }

    public Map<String, Integer> getPerTipeAntar() { return perTipeAntar; }
}
