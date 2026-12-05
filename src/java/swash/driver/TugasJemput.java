package swash.driver;

import swash.pesanan.Order;
import swash.pesanan.StatusPesanan;

public class TugasJemput extends Tugas {

    public TugasJemput(Order order) {
        super(order);
    }

    @Override
    public String getJenis() {
        return "jemput";
    }

    @Override
    public String getLabelJenis() {
        return "Jemput";
    }

    @Override
    public String mapStatusAksi(String aksi) {
        if ("dalam_perjalanan".equals(aksi)) {
            return StatusPesanan.MENUNGGU_PICKUP.getKode();
        }
        if ("dijemput".equals(aksi)) {
            return StatusPesanan.MENUNGGU_KONFIRMASI.getKode();
        }
        return aksi;
    }
}
