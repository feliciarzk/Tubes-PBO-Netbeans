package swash.profil;

import java.util.Map;

public class Admin extends User {

    public Admin() {
        super("admin");
    }

    @Override
    public String getDashboardUrl() {
        return "/admin/dashboard";
    }

    @Override
    public String getRoleLabel() {
        return "Administrator";
    }

    @Override
    public Map<String, String> getInfoProfil() {
        Map<String, String> info = infoDasar();
        info.put("Peran", getRoleLabel());
        return info;
    }
}
