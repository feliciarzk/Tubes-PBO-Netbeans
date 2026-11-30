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

public class TransferBank implements Pembayaran {

    private String noRekening;
    private String bank;

    public TransferBank(String noRekening, String bank) {
        this.noRekening = noRekening;
        this.bank = bank;
    }

    @Override
    public boolean proses(Tagihan t) {
        return t != null && validasi() && t.getTotal() > 0;
    }

    @Override
    public boolean validasi() {
        return noRekening != null && !noRekening.isBlank()
                && bank != null && !bank.isBlank();
    }

    public String getNoRekening() {
        return noRekening;
    }

    public void setNoRekening(String noRekening) {
        this.noRekening = noRekening;
    }

    public String getBank() {
        return bank;
    }

    public void setBank(String bank) {
        this.bank = bank;
    }
}
