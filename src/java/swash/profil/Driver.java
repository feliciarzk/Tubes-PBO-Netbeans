package swash.profil;

import java.util.Map;

public class Driver extends User {

    public Driver() {
        super("driver");
    }

    @Override
    public String getDashboardUrl() {
        return "/driver/dashboard";
    }

    @Override
    public String getRoleLabel() {
        return "Driver";
    }

    @Override
    public Map<String, String> getInfoProfil() {
        Map<String, String> info = infoDasar();
        info.put("Kendaraan", getVehicle() != null ? getVehicle() : "-");
        info.put("Plat Nomor", getPlate() != null ? getPlate() : "-");
        return info;
    }
}
