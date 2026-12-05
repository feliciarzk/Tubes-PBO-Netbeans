package swash.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import swash.config.DBConnection;
import swash.config.SwashConfig;
import swash.pesanan.Layanan;
import swash.pesanan.Order;

public class OrderDAO {

    private static final String BASE_SELECT = """
        SELECT o.*,
               c.name AS joined_customer_name,
               c.phone AS joined_customer_phone,
               d.name AS joined_driver_name
        FROM orders o
        LEFT JOIN users c ON o.customer_id = c.id
        LEFT JOIN users d ON o.driver_id = d.id
    """;

    private Order mapRow(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setId(rs.getInt("id"));
        o.setCode(rs.getString("code"));
        o.setCustomerId(rs.getInt("customer_id"));
        int drv = rs.getInt("driver_id");
        o.setDriverId(rs.wasNull() ? null : drv);
        o.setService(rs.getString("service"));
        o.setDeliveryType(rs.getString("delivery_type"));
        o.setAddressType(rs.getString("address_type"));
        o.setAddress(rs.getString("address"));

        double lat = rs.getDouble("lat");
        o.setLat(rs.wasNull() ? null : lat);
        double lng = rs.getDouble("lng");
        o.setLng(rs.wasNull() ? null : lng);

        o.setPickupDate(rs.getString("pickup_date"));
        o.setPickupTime(rs.getString("pickup_time"));

        double w = rs.getDouble("weight");
        o.setWeight(rs.wasNull() ? null : w);
        double dw = rs.getDouble("driver_weight");
        o.setDriverWeight(rs.wasNull() ? null : dw);

        o.setWeighedAt(rs.getString("weighed_at"));
        o.setApprovedAt(rs.getString("approved_at"));
        int p = rs.getInt("price");
        o.setPrice(rs.wasNull() ? null : p);

        o.setStatus(rs.getString("status"));
        o.setPaymentMethod(rs.getString("payment_method"));
        o.setPaymentStatus(rs.getString("payment_status"));
        o.setPaymentProof(rs.getString("payment_proof"));
        o.setPaymentSender(rs.getString("payment_sender"));
        o.setPaymentNote(rs.getString("payment_note"));
        o.setPaymentRejectReason(rs.getString("payment_reject_reason"));
        o.setPaidAt(rs.getString("paid_at"));
        o.setSource(rs.getString("source"));
        o.setCustomerName(rs.getString("customer_name"));
        o.setCustomerPhone(rs.getString("customer_phone"));
        o.setCreatedAt(rs.getString("created_at"));
        o.setUpdatedAt(rs.getString("updated_at"));

        o.setJoinedCustomerName(rs.getString("joined_customer_name"));
        o.setJoinedCustomerPhone(rs.getString("joined_customer_phone"));
        o.setJoinedDriverName(rs.getString("joined_driver_name"));
        return o;
    }

    public List<Order> findAll() throws SQLException {
        List<Order> list = new ArrayList<>();
        String sql = BASE_SELECT + " ORDER BY o.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    public Order findById(int id) throws SQLException {
        String sql = BASE_SELECT + " WHERE o.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public List<Order> findByCustomerId(int customerId) throws SQLException {
        List<Order> list = new ArrayList<>();
        String sql = BASE_SELECT + " WHERE o.customer_id = ? ORDER BY o.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Order> findByDriverId(int driverId) throws SQLException {
        List<Order> list = new ArrayList<>();
        String sql = BASE_SELECT + " WHERE o.driver_id = ? OR (o.driver_id IS NULL AND o.status IN ('menunggu_pickup','menunggu_konfirmasi')) ORDER BY o.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, driverId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public Order createOnlineOrder(int customerId, String service, String deliveryType, String addressType,
                                   String address, String pickupDate, String pickupTime) throws SQLException {
        return createOnlineOrder(customerId, service, deliveryType, addressType, address, null, null, pickupDate, pickupTime);
    }

    public Order createOnlineOrder(int customerId, String service, String deliveryType, String addressType,
                                   String address, Double lat, Double lng, String pickupDate, String pickupTime) throws SQLException {
        String status = "antar_jemput".equals(deliveryType) ? "menunggu_pickup" : "menunggu_konfirmasi";
        String sql = """
            INSERT INTO orders (customer_id, service, delivery_type, address_type, address, lat, lng, pickup_date, pickup_time, status, source, created_at, updated_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'online', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
        """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, customerId);
            ps.setString(2, service);
            ps.setString(3, deliveryType);
            ps.setString(4, addressType);
            ps.setString(5, address);
            if (lat != null) ps.setDouble(6, lat); else ps.setNull(6, Types.REAL);
            if (lng != null) ps.setDouble(7, lng); else ps.setNull(7, Types.REAL);
            ps.setString(8, pickupDate);
            ps.setString(9, pickupTime);
            ps.setString(10, status);
            ps.executeUpdate();
            return finalizeCode(conn, ps);
        }
    }

    public Order createOfflineOrder(int adminOrWalkinCustomerId, String customerName, String customerPhone,
                                    String service, double weight, String paymentMethod, boolean paidNow) throws SQLException {
        int price = Layanan.fromKode(service).hitungBiaya(weight);
        String status = paidNow ? "diproses" : "menunggu_pembayaran";
        String paymentStatus = paidNow ? "paid" : null;
        String sql = """
            INSERT INTO orders (customer_id, customer_name, customer_phone, service, delivery_type, address_type, address,
                                weight, price, status, payment_method, payment_status, paid_at, source, approved_at, created_at, updated_at)
            VALUES (?, ?, ?, ?, 'antar_saja', 'outlet', ?, ?, ?, ?, ?, ?, ?, 'offline', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
        """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, adminOrWalkinCustomerId);
            ps.setString(2, customerName);
            ps.setString(3, customerPhone);
            ps.setString(4, service);
            ps.setString(5, SwashConfig.OUTLET_ADDRESS);
            ps.setDouble(6, weight);
            ps.setInt(7, price);
            ps.setString(8, status);
            ps.setString(9, paymentMethod);
            if (paymentStatus != null) ps.setString(10, paymentStatus); else ps.setNull(10, Types.VARCHAR);
            if (paidNow) ps.setString(11, java.time.LocalDateTime.now().toString()); else ps.setNull(11, Types.VARCHAR);
            ps.executeUpdate();
            return finalizeCode(conn, ps);
        }
    }

    private Order finalizeCode(Connection conn, PreparedStatement ps) throws SQLException {
        try (ResultSet keys = ps.getGeneratedKeys()) {
            if (keys.next()) {
                int newId = keys.getInt(1);
                String code = String.format("SW-%05d", newId);
                try (PreparedStatement up = conn.prepareStatement("UPDATE orders SET code = ? WHERE id = ?")) {
                    up.setString(1, code);
                    up.setInt(2, newId);
                    up.executeUpdate();
                }
                return findById(newId);
            }
        }
        return null;
    }

    public void updateDriverWeight(int orderId, int driverId, double weight, String service) throws SQLException {
        int price = Layanan.fromKode(service).hitungBiaya(weight);
        String sql = """
            UPDATE orders
            SET driver_id = COALESCE(driver_id, ?),
                weight = ?, driver_weight = ?, price = ?,
                weighed_at = CURRENT_TIMESTAMP,
                status = 'menunggu_konfirmasi',
                updated_at = CURRENT_TIMESTAMP
            WHERE id = ?
        """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, driverId);
            ps.setDouble(2, weight);
            ps.setDouble(3, weight);
            ps.setInt(4, price);
            ps.setInt(5, orderId);
            ps.executeUpdate();
        }
    }

    public void updateStatus(int orderId, String status) throws SQLException {
        String sql = "UPDATE orders SET status = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, orderId);
            ps.executeUpdate();
        }
    }

    public void approveAndBill(int orderId, double weight, String service) throws SQLException {
        int price = Layanan.fromKode(service).hitungBiaya(weight);
        String sql = """
            UPDATE orders
            SET weight = ?, price = ?, status = 'menunggu_pembayaran',
                approved_at = CURRENT_TIMESTAMP, updated_at = CURRENT_TIMESTAMP
            WHERE id = ?
        """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDouble(1, weight);
            ps.setInt(2, price);
            ps.setInt(3, orderId);
            ps.executeUpdate();
        }
    }

    public void assignDriver(int orderId, int driverId) throws SQLException {
        String sql = "UPDATE orders SET driver_id = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, driverId);
            ps.setInt(2, orderId);
            ps.executeUpdate();
        }
    }

    public void accOrder(int orderId, int driverId, String pickupTime) throws SQLException {
        String sql = "UPDATE orders SET driver_id = ?, pickup_time = COALESCE(?, pickup_time), status = 'menunggu_pickup', updated_at = CURRENT_TIMESTAMP WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (driverId > 0) ps.setInt(1, driverId); else ps.setNull(1, Types.INTEGER);
            if (pickupTime != null && !pickupTime.isBlank()) ps.setString(2, pickupTime); else ps.setNull(2, Types.VARCHAR);
            ps.setInt(3, orderId);
            ps.executeUpdate();
        }
    }

    public void rejectWeight(int orderId) throws SQLException {
        String sql = "UPDATE orders SET weight = NULL, driver_weight = NULL, price = NULL, weighed_at = NULL, status = 'menunggu_pickup', updated_at = CURRENT_TIMESTAMP WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.executeUpdate();
        }
    }

    public void deliverOrder(int orderId, int driverId) throws SQLException {
        String sql = "UPDATE orders SET driver_id = COALESCE(?, driver_id), status = 'diantar', updated_at = CURRENT_TIMESTAMP WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (driverId > 0) ps.setInt(1, driverId); else ps.setNull(1, Types.INTEGER);
            ps.setInt(2, orderId);
            ps.executeUpdate();
        }
    }

    public void finishOrder(int orderId, String paymentMethod) throws SQLException {
        String sql = """
            UPDATE orders
            SET status = 'selesai',
                payment_method = COALESCE(?, payment_method),
                payment_status = 'paid',
                paid_at = COALESCE(paid_at, CURRENT_TIMESTAMP),
                updated_at = CURRENT_TIMESTAMP
            WHERE id = ?
        """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (paymentMethod != null && !paymentMethod.isBlank()) ps.setString(1, paymentMethod); else ps.setNull(1, Types.VARCHAR);
            ps.setInt(2, orderId);
            ps.executeUpdate();
        }
    }

    public void submitPayment(int orderId, String method, String sender, String note) throws SQLException {
        submitPayment(orderId, method, sender, note, null);
    }

    public void submitPayment(int orderId, String method, String sender, String note, String paymentProof) throws SQLException {
        String sql = """
            UPDATE orders
            SET payment_method = ?, payment_status = 'review', payment_sender = ?, payment_note = ?,
                payment_proof = COALESCE(?, payment_proof),
                payment_reject_reason = NULL, updated_at = CURRENT_TIMESTAMP
            WHERE id = ?
        """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, method);
            ps.setString(2, sender);
            ps.setString(3, note);
            if (paymentProof != null && !paymentProof.isBlank()) ps.setString(4, paymentProof); else ps.setNull(4, Types.VARCHAR);
            ps.setInt(5, orderId);
            ps.executeUpdate();
        }
    }

    public void verifyPayment(int orderId) throws SQLException {
        String sql = """
            UPDATE orders
            SET payment_status = 'paid', paid_at = CURRENT_TIMESTAMP,
                status = CASE WHEN status = 'menunggu_pembayaran' THEN 'diproses' ELSE status END,
                updated_at = CURRENT_TIMESTAMP
            WHERE id = ?
        """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.executeUpdate();
        }
    }

    public void rejectPayment(int orderId, String reason) throws SQLException {
        String sql = """
            UPDATE orders
            SET payment_status = 'rejected', payment_reject_reason = ?,
                updated_at = CURRENT_TIMESTAMP
            WHERE id = ?
        """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, reason);
            ps.setInt(2, orderId);
            ps.executeUpdate();
        }
    }

    public Map<String, Object> getAdminStats() throws SQLException {
        Map<String, Object> stats = new LinkedHashMap<>();
        String sql = """
            SELECT
                COUNT(*) AS total_orders,
                COALESCE(SUM(CASE WHEN status IN ('menunggu_pickup','menunggu_konfirmasi') THEN 1 ELSE 0 END), 0) AS pending_orders,
                COALESCE(SUM(CASE WHEN status = 'diproses' THEN 1 ELSE 0 END), 0) AS processing_orders,
                COALESCE(SUM(CASE WHEN status = 'selesai' THEN 1 ELSE 0 END), 0) AS completed_orders,
                COALESCE(SUM(CASE WHEN payment_status = 'review' THEN 1 ELSE 0 END), 0) AS review_payments,
                COALESCE(SUM(CASE WHEN paid_at IS NOT NULL OR payment_status = 'paid' THEN COALESCE(price, 0) ELSE 0 END), 0) AS total_revenue
            FROM orders
        """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                stats.put("totalOrders", rs.getInt("total_orders"));
                stats.put("pendingOrders", rs.getInt("pending_orders"));
                stats.put("processingOrders", rs.getInt("processing_orders"));
                stats.put("completedOrders", rs.getInt("completed_orders"));
                stats.put("reviewPayments", rs.getInt("review_payments"));
                stats.put("totalRevenue", rs.getLong("total_revenue"));
            }
        }
        return stats;
    }
}
