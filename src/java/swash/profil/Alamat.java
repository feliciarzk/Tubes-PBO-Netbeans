package swash.profil;

public class Alamat {
    private final String alamatLengkap;

    public Alamat(String alamatLengkap) {
        this.alamatLengkap = alamatLengkap != null ? alamatLengkap.trim() : "";
    }

    public boolean validasi() {
        return !alamatLengkap.isEmpty();
    }

    public String getAlamatLengkap() {
        return validasi() ? alamatLengkap : "-";
    }

    @Override
    public String toString() {
        return getAlamatLengkap();
    }
}
