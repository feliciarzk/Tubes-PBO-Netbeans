package pembayaran;

public class TransferBank implements Pembayaran {
    private String noRekening;
    private String bank;

    public TransferBank(String noRekening, String bank) {
        this.noRekening = noRekening == null ? "" : noRekening.trim();
        this.bank = bank == null ? "" : bank.trim();
    }

    @Override
    public boolean validasi() {
        return !bank.isBlank() && noRekening.matches("\\d{8,20}");
    }

    @Override
    public boolean proses(Tagihan t) {
        return t != null && t.getTotal() > 0;
    }

    @Override
    public String getNama() {
        return "Transfer Bank " + bank;
    }

    public String getNoRekening() { return noRekening; }
    public String getBank() { return bank; }
}
