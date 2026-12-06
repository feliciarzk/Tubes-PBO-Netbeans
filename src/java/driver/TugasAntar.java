package driver;

import pesanan.Pesanan;
import pesanan.StatusPesanan;
import profil.Driver;

public class TugasAntar extends Tugas {
    private String penerima;

    public TugasAntar(Pesanan pesanan, Driver driver) {
        super(pesanan, driver);
    }

    @Override
    public void jalankan() {
        if (!"ditugaskan".equals(status)) {
            throw new IllegalStateException("Tugas sudah dijalankan");
        }
        if (pesanan.getStatus() != StatusPesanan.DIPROSES) {
            throw new IllegalStateException("Pesanan belum siap diantar");
        }
        pesanan.ubahStatus();
        updateStatus();
    }

    public void konfirmasiTerima(String namaPenerima) {
        if (!"berjalan".equals(status)) {
            throw new IllegalStateException("Mulai tugas antar terlebih dahulu");
        }
        if (namaPenerima == null || namaPenerima.isBlank()) {
            throw new IllegalArgumentException("Nama penerima wajib diisi");
        }
        penerima = namaPenerima.trim();
        pesanan.ubahStatus();
        updateStatus();
    }

    public void konfirmasiTerima() {
        konfirmasiTerima(pesanan.getCustomer().getNama());
    }

    @Override
    public String getJenis() {
        return "Antar";
    }

    public String getPenerima() { return penerima; }
}
