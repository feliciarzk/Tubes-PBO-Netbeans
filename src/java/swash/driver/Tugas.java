package swash.driver;

import swash.pesanan.Order;

public abstract class Tugas {
    protected final Order order;

    protected Tugas(Order order) {
        if (order == null) {
            throw new IllegalArgumentException("Pesanan pada tugas driver tidak boleh kosong.");
        }
        this.order = order;
    }

    public static Tugas fromOrder(Order order) {
        if ("diantar".equals(order.getStatus())) {
            return new TugasAntar(order);
        }
        return new TugasJemput(order);
    }

    public Order getOrder() { return order; }

    public Lokasi getLokasiTujuan() {
        return new Lokasi(order.getLat(), order.getLng());
    }

    public abstract String getJenis();

    public abstract String getLabelJenis();

    public abstract String mapStatusAksi(String aksi);
}
