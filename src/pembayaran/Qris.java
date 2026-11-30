/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pembayaran;

/**
 *
 * @author LOQ
 */
package pembayaran;

public class Qris implements Pembayaran {

    private String kodeQr;

    public Qris(String kodeQr) {
        this.kodeQr = kodeQr;
    }

    @Override
    public boolean proses(Tagihan t) {
        return t != null && validasi() && t.getTotal() > 0;
    }

    @Override
    public boolean validasi() {
        return kodeQr != null && !kodeQr.isBlank();
    }

    public String getKodeQr() {
        return kodeQr;
    }

    public void setKodeQr(String kodeQr) {
        this.kodeQr = kodeQr;
    }
}