package profil;

public class Alamat {
    private String jalan;
    private String kota;

    public Alamat(String jalan, String kota) {
        this.jalan = jalan == null ? "" : jalan.trim();
        this.kota = kota == null ? "" : kota.trim();
    }

    public String getAlamatLengkap() {
        return jalan + ", " + kota;
    }

    public boolean validasi() {
        return !jalan.isBlank() && !kota.isBlank();
    }

    public String getJalan() { return jalan; }
    public String getKota() { return kota; }
}
