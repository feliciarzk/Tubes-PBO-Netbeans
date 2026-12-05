package swash.driver;

import swash.pesanan.Order;
import swash.pesanan.StatusPesanan;

public class TugasAntar extends Tugas {

    public TugasAntar(Order order) {
        super(order);
    }

    @Override
    public String getJenis() {
        return "antar";
    }

    @Override
    public String getLabelJenis() {
        return "Antar";
    }

    @Override
    public String mapStatusAksi(String aksi) {
        if ("sedang_diantar".equals(aksi)) {
            return StatusPesanan.DIANTAR.getKode();
        }
        if ("selesai".equals(aksi)) {
            return StatusPesanan.SELESAI.getKode();
        }
        return aksi;
    }
}
