package profil;

import java.util.Map;

public class Customer extends User {
    private Alamat alamatProfil;

    public Customer(int id, String kode, String nama, String email, String password, String phone,
                    Alamat alamatProfil) {
        super(id, kode, nama, email, password, phone);
        this.alamatProfil = alamatProfil;
    }

    @Override
    public String getDashboardUrl() {
        return "/customer/dashboard";
    }

    @Override
    public Map<String, String> getInfoProfil() {
        Map<String, String> info = infoDasar();
        info.put("Alamat", alamatProfil == null ? "-" : alamatProfil.getAlamatLengkap());
        return info;
    }

    public void ubahAlamat(Alamat a) {
        if (a == null || !a.validasi()) {
            throw new IllegalArgumentException("Jalan dan kota wajib diisi");
        }
        this.alamatProfil = a;
    }

    public Alamat getAlamatProfil() { return alamatProfil; }
}
