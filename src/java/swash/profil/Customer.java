package swash.profil;

import java.util.Map;

public class Customer extends User {

    public Customer() {
        super("customer");
    }

    @Override
    public String getDashboardUrl() {
        return "/customer/dashboard";
    }

    @Override
    public String getRoleLabel() {
        return "Pelanggan";
    }

    @Override
    public Map<String, String> getInfoProfil() {
        Map<String, String> info = infoDasar();
        info.put("Alamat", getAlamatObj().getAlamatLengkap());
        return info;
    }
}
