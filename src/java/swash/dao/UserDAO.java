package swash.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import swash.config.DBConnection;
import swash.profil.User;

public class UserDAO {

    private User mapRow(ResultSet rs) throws SQLException {
        String role = rs.getString("role");
        User u = User.fromRole(role);
        u.setId(rs.getInt("id"));
        u.setCode(rs.getString("code"));
        u.setName(rs.getString("name"));
        u.setEmail(rs.getString("email"));
        u.setPassword(rs.getString("password"));
        u.setRole(role);
        u.setPhone(rs.getString("phone"));
        u.setAddress(rs.getString("address"));
        u.setVehicle(rs.getString("vehicle"));
        u.setPlate(rs.getString("plate"));
        u.setEmailVerifiedAt(rs.getString("email_verified_at"));
        u.setRememberToken(rs.getString("remember_token"));
        u.setCreatedAt(rs.getString("created_at"));
        u.setUpdatedAt(rs.getString("updated_at"));
        return u;
    }

    public User findById(int id) throws SQLException {
        String sql = "SELECT * FROM users WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public User findByEmail(String email) throws SQLException {
        String sql = "SELECT * FROM users WHERE LOWER(email) = LOWER(?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public User authenticate(String email, String rawPassword) throws SQLException {
        User u = findByEmail(email);
        if (u != null && DBConnection.verifyPassword(rawPassword, u.getPassword())) {
            return u;
        }
        return null;
    }

    public User createCustomer(String name, String email, String rawPassword, String phone, String address) throws SQLException {
        String sql = "INSERT INTO users (name, email, password, role, phone, address, created_at, updated_at) VALUES (?, ?, ?, 'customer', ?, ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, DBConnection.sha256(rawPassword));
            ps.setString(4, phone);
            ps.setString(5, address);
            ps.executeUpdate();

            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int newId = keys.getInt(1);
                    String code = String.format("PL-%03d", newId);
                    try (PreparedStatement up = conn.prepareStatement("UPDATE users SET code = ? WHERE id = ?")) {
                        up.setString(1, code);
                        up.setInt(2, newId);
                        up.executeUpdate();
                    }
                    return findById(newId);
                }
            }
        }
        return null;
    }

    public void updateProfile(int userId, String name, String email, String phone, String address, String vehicle, String plate) throws SQLException {
        String sql = "UPDATE users SET name = ?, email = ?, phone = ?, address = ?, vehicle = ?, plate = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, phone);
            ps.setString(4, address);
            ps.setString(5, vehicle);
            ps.setString(6, plate);
            ps.setInt(7, userId);
            ps.executeUpdate();
        }
    }

    public void updatePassword(int userId, String newRawPassword) throws SQLException {
        String sql = "UPDATE users SET password = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, DBConnection.sha256(newRawPassword));
            ps.setInt(2, userId);
            ps.executeUpdate();
        }
    }

    public void deleteUser(int userId) throws SQLException {
        String sql = "DELETE FROM users WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }
    }

    public List<User> findAllDrivers() throws SQLException {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users WHERE role = 'driver' ORDER BY id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public int countByRole(String role) throws SQLException {
        String sql = "SELECT COUNT(*) FROM users WHERE role = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, role);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }
}
