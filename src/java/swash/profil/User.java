package swash.profil;

import java.util.LinkedHashMap;
import java.util.Map;

public abstract class User {
    private int id;
    private String code;
    private String name;
    private String email;
    private String password;
    private String role;
    private String phone;
    private String address;
    private String vehicle;
    private String plate;
    private String emailVerifiedAt;
    private String rememberToken;
    private String createdAt;
    private String updatedAt;

    protected User(String role) {
        this.role = role;
    }

    public static User fromRole(String role) {
        if ("admin".equalsIgnoreCase(role)) {
            return new Admin();
        }
        if ("driver".equalsIgnoreCase(role)) {
            return new Driver();
        }
        return new Customer();
    }

    public abstract String getDashboardUrl();

    public abstract String getRoleLabel();

    public abstract Map<String, String> getInfoProfil();

    protected Map<String, String> infoDasar() {
        Map<String, String> info = new LinkedHashMap<>();
        info.put("Kode", code != null ? code : "-");
        info.put("Nama", name != null ? name : "-");
        info.put("Email", email != null ? email : "-");
        info.put("No. HP", phone != null ? phone : "-");
        return info;
    }

    public Alamat getAlamatObj() {
        return new Alamat(address);
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getVehicle() { return vehicle; }
    public void setVehicle(String vehicle) { this.vehicle = vehicle; }

    public String getPlate() { return plate; }
    public void setPlate(String plate) { this.plate = plate; }

    public String getEmailVerifiedAt() { return emailVerifiedAt; }
    public void setEmailVerifiedAt(String emailVerifiedAt) { this.emailVerifiedAt = emailVerifiedAt; }

    public String getRememberToken() { return rememberToken; }
    public void setRememberToken(String rememberToken) { this.rememberToken = rememberToken; }

    public String getCreatedAt() { return createdAt; }
    public void setCreatedAt(String createdAt) { this.createdAt = createdAt; }

    public String getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(String updatedAt) { this.updatedAt = updatedAt; }

    public boolean isAdmin() { return this instanceof Admin || "admin".equals(role); }
    public boolean isDriver() { return this instanceof Driver || "driver".equals(role); }
    public boolean isCustomer() { return this instanceof Customer || "customer".equals(role); }
}
