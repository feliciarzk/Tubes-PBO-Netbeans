/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pesanan;

/**
 *
 * @author Selvi Alfiana
 */
public enum StatusPesanan {

    MENUNGGU_PICKUP("Menunggu Pickup"),
    MENUNGGU_KONFIRMASI("Menunggu Konfirmasi"),
    MENUNGGU_PEMBAYARAN("Menunggu Pembayaran"),
    DIPROSES("Diproses"),
    DIANTAR("Diantar"),
    SELESAI("Selesai");

    private final String label;

    StatusPesanan(String label) {
        this.label = label;
    }

    public String getLabel() {
        return label;
    }
}
