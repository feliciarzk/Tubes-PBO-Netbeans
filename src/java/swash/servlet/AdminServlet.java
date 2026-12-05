package swash.servlet;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import swash.config.DBConnection;
import swash.config.SwashConfig;
import swash.dao.OrderDAO;
import swash.dao.UserDAO;
import swash.pesanan.Order;
import swash.profil.User;

@WebServlet(urlPatterns = {"/admin/*"})
public class AdminServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final UserDAO userDAO = new UserDAO();

    private User requireAdmin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !(session.getAttribute("user") instanceof User u)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return null;
        }
        if (!u.isAdmin()) {
            resp.sendRedirect(req.getContextPath() + u.getDashboardUrl());
            return null;
        }
        return u;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User admin = requireAdmin(req, resp);
        if (admin == null) return;

        String path = req.getPathInfo();
        if (path == null || "/".equals(path)) path = "/dashboard";

        if ("/driver/locations".equals(path)) {
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write("[]");
            return;
        }

        try {
            List<Order> orders = orderDAO.findAll();
            List<User> drivers = userDAO.findAllDrivers();
            Map<String, Object> stats = orderDAO.getAdminStats();

            req.setAttribute("orders", orders);
            req.setAttribute("drivers", drivers);
            req.setAttribute("stats", stats);
            req.setAttribute("services", SwashConfig.SERVICE_NAMES);

            switch (path) {
                case "/dashboard" -> {
                    req.setAttribute("customerCount", userDAO.countByRole("customer"));
                    req.setAttribute("driverCount", drivers.size());
                    req.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(req, resp);
                }
                case "/pesanan" -> req.getRequestDispatcher("/WEB-INF/views/admin/orders.jsp").forward(req, resp);
                case "/pembayaran" -> {
                    List<Order> paymentOrders = orders.stream()
                            .filter(o -> o.getPrice() != null && o.getPrice() > 0)
                            .toList();
                    req.setAttribute("paymentOrders", paymentOrders);
                    req.getRequestDispatcher("/WEB-INF/views/admin/payments.jsp").forward(req, resp);
                }
                case "/jadwal-pickup" -> {
                    List<Order> pickups = orders.stream()
                            .filter(o -> "antar_jemput".equals(o.getDeliveryType()))
                            .toList();
                    req.setAttribute("pickups", pickups);
                    req.getRequestDispatcher("/WEB-INF/views/admin/schedules.jsp").forward(req, resp);
                }
                case "/driver" -> req.getRequestDispatcher("/WEB-INF/views/admin/drivers.jsp").forward(req, resp);
                case "/shift" -> req.getRequestDispatcher("/WEB-INF/views/admin/shift.jsp").forward(req, resp);
                case "/laporan" -> req.getRequestDispatcher("/WEB-INF/views/admin/reports.jsp").forward(req, resp);
                case "/profil" -> req.getRequestDispatcher("/WEB-INF/views/admin/profile.jsp").forward(req, resp);
                default -> resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User admin = requireAdmin(req, resp);
        if (admin == null) return;

        String path = req.getPathInfo();
        if (path == null) path = "";
        HttpSession session = req.getSession();

        try {
            switch (path) {
                case "/pesanan/offline" -> {
                    String custName = param(req, "nama", "customer_name");
                    String custPhone = param(req, "hp", "customer_phone");
                    String service = req.getParameter("service");
                    double weight = parseDouble(param(req, "berat", "weight"));
                    String method = param(req, "metode", "payment_method");
                    boolean paidNow = "1".equals(param(req, "lunas", "paid_now"));
                    if (weight <= 0) weight = 1;
                    Order created = orderDAO.createOfflineOrder(admin.getId(), custName, custPhone, service, weight, method, paidNow);
                    if (created != null) session.setAttribute("strukId", created.getId());
                    session.setAttribute("flashSuccess", "Pesanan offline berhasil ditambahkan.");
                    resp.sendRedirect(req.getContextPath() + "/admin/pesanan");
                }
                case "/pesanan/acc" -> {
                    int id = parseId(req);
                    Order o = orderDAO.findById(id);
                    if (o != null) {
                        int driverId = parseInt(req.getParameter("driver_id"));
                        String jam = req.getParameter("jam");
                        if (driverId > 0 || (jam != null && !jam.isBlank())) {
                            orderDAO.accOrder(id, driverId, jam != null ? jam.replace(":", ".") : null);
                            session.setAttribute("flashSuccess", "Pesanan " + o.getCode() + " di-ACC dan driver ditugaskan.");
                        } else {
                            double weight = parseDouble(req.getParameter("weight"));
                            if (weight <= 0 && o.getWeight() != null) weight = o.getWeight();
                            if (weight <= 0) weight = 1;
                            orderDAO.approveAndBill(id, weight, o.getService());
                            session.setAttribute("flashSuccess", "Pesanan " + o.getCode() + " disetujui dan tagihan dikirim.");
                        }
                    }
                    redirectBack(req, resp, "/admin/pesanan");
                }
                case "/pesanan/verify" -> {
                    int id = parseId(req);
                    Order o = orderDAO.findById(id);
                    if (o != null) {
                        double weight = parseDouble(req.getParameter("weight"));
                        if (weight <= 0 && o.getWeight() != null) weight = o.getWeight();
                        if (weight <= 0 && o.getDriverWeight() != null) weight = o.getDriverWeight();
                        if (weight <= 0) weight = 1;
                        orderDAO.approveAndBill(id, weight, o.getService());
                        session.setAttribute("flashSuccess", "Berat pesanan " + o.getCode() + " diverifikasi dan tagihan dikirim.");
                    }
                    redirectBack(req, resp, "/admin/pesanan");
                }
                case "/pesanan/reject" -> {
                    int id = parseId(req);
                    Order o = orderDAO.findById(id);
                    if (o != null) {
                        orderDAO.rejectWeight(id);
                        session.setAttribute("flashSuccess", "Berat pesanan " + o.getCode() + " ditolak. Driver diminta menimbang ulang.");
                    }
                    redirectBack(req, resp, "/admin/pesanan");
                }
                case "/pesanan/deliver" -> {
                    int id = parseId(req);
                    int driverId = parseInt(req.getParameter("driver_id"));
                    orderDAO.deliverOrder(id, driverId);
                    session.setAttribute("flashSuccess", "Pesanan dikirim ke driver untuk diantar.");
                    resp.sendRedirect(req.getContextPath() + "/admin/pesanan");
                }
                case "/pesanan/finish" -> {
                    int id = parseId(req);
                    String metode = req.getParameter("metode");
                    orderDAO.finishOrder(id, metode);
                    session.setAttribute("flashSuccess", "Pesanan ditandai selesai.");
                    resp.sendRedirect(req.getContextPath() + "/admin/pesanan");
                }
                case "/pesanan/status" -> {
                    int id = parseId(req);
                    String status = req.getParameter("status");
                    if (status != null && !status.isBlank()) {
                        orderDAO.updateStatus(id, status);
                        session.setAttribute("flashSuccess", "Status pesanan diperbarui.");
                    }
                    resp.sendRedirect(req.getContextPath() + "/admin/pesanan");
                }
                case "/pesanan/driver" -> {
                    int id = parseId(req);
                    int driverId = parseInt(req.getParameter("driver_id"));
                    if (id > 0 && driverId > 0) {
                        orderDAO.assignDriver(id, driverId);
                        session.setAttribute("flashSuccess", "Driver berhasil ditugaskan.");
                    }
                    String back = req.getParameter("back");
                    resp.sendRedirect(req.getContextPath() + ("driver".equals(back) ? "/admin/driver" : "/admin/pesanan"));
                }
                case "/pembayaran/verifikasi" -> {
                    int id = parseId(req);
                    orderDAO.verifyPayment(id);
                    session.setAttribute("flashSuccess", "Pembayaran diverifikasi. Pesanan masuk proses cuci.");
                    resp.sendRedirect(req.getContextPath() + "/admin/pembayaran");
                }
                case "/pembayaran/tolak" -> {
                    int id = parseId(req);
                    String reason = req.getParameter("reason");
                    orderDAO.rejectPayment(id, reason != null && !reason.isBlank() ? reason : "Bukti pembayaran tidak valid");
                    session.setAttribute("flashSuccess", "Pembayaran ditolak.");
                    resp.sendRedirect(req.getContextPath() + "/admin/pembayaran");
                }
                case "/profil/update" -> {
                    userDAO.updateProfile(
                        admin.getId(),
                        req.getParameter("name"),
                        req.getParameter("email"),
                        req.getParameter("phone"),
                        req.getParameter("address"),
                        null, null
                    );
                    session.setAttribute("user", userDAO.findById(admin.getId()));
                    session.setAttribute("flashSuccess", "Profil admin diperbarui.");
                    resp.sendRedirect(req.getContextPath() + "/admin/profil");
                }
                case "/profil/password" -> {
                    String current = req.getParameter("current_password");
                    String newPass = req.getParameter("password");
                    String confirm = req.getParameter("password_confirmation");
                    if (!DBConnection.verifyPassword(current, admin.getPassword())) {
                        session.setAttribute("flashError", "Password saat ini salah.");
                    } else if (newPass == null || newPass.length() < 6 || !newPass.equals(confirm)) {
                        session.setAttribute("flashError", "Password baru minimal 6 karakter dan harus cocok.");
                    } else {
                        userDAO.updatePassword(admin.getId(), newPass);
                        session.setAttribute("user", userDAO.findById(admin.getId()));
                        session.setAttribute("flashSuccess", "Password admin berhasil diubah.");
                    }
                    resp.sendRedirect(req.getContextPath() + "/admin/profil");
                }
                default -> resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    private void redirectBack(HttpServletRequest req, HttpServletResponse resp, String fallback) throws IOException {
        String ref = req.getHeader("Referer");
        if (ref != null && ref.contains("/admin/dashboard")) {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
        } else {
            resp.sendRedirect(req.getContextPath() + fallback);
        }
    }

    private String param(HttpServletRequest req, String primary, String fallback) {
        String v = req.getParameter(primary);
        return (v != null && !v.isBlank()) ? v : req.getParameter(fallback);
    }

    private int parseId(HttpServletRequest req) {
        int id = parseInt(req.getParameter("order_id"));
        if (id <= 0) id = parseInt(req.getParameter("id"));
        return id;
    }

    private int parseInt(String val) {
        try { return Integer.parseInt(val); } catch (Exception e) { return 0; }
    }

    private double parseDouble(String val) {
        try { return Double.parseDouble(val); } catch (Exception e) { return 0; }
    }
}
