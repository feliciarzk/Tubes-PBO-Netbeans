package swash.servlet;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import swash.config.DBConnection;
import swash.config.SwashConfig;
import swash.dao.OrderDAO;
import swash.dao.UserDAO;
import swash.pesanan.Order;
import swash.pembayaran.Pembayaran;
import swash.profil.User;

@WebServlet(urlPatterns = {"/customer/*"})
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 10 * 1024 * 1024)
public class CustomerServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final UserDAO userDAO = new UserDAO();

    private User requireCustomer(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !(session.getAttribute("user") instanceof User u)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return null;
        }
        if (!u.isCustomer()) {
            resp.sendRedirect(req.getContextPath() + u.getDashboardUrl());
            return null;
        }
        return u;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User user = requireCustomer(req, resp);
        if (user == null) return;

        String path = req.getPathInfo();
        if (path == null || "/".equals(path)) path = "/dashboard";

        try {
            List<Order> orders = orderDAO.findByCustomerId(user.getId());
            req.setAttribute("orders", orders);

            switch (path) {
                case "/dashboard" -> {
                    long activeCount = orders.stream().filter(o -> !"selesai".equals(o.getStatus()) && !"ditolak".equals(o.getStatus())).count();
                    long unpaidCount = orders.stream().filter(o -> "menunggu_pembayaran".equals(o.getStatus()) && !"review".equals(o.getPaymentState())).count();
                    long completedCount = orders.stream().filter(o -> "selesai".equals(o.getStatus())).count();
                    req.setAttribute("activeCount", activeCount);
                    req.setAttribute("unpaidCount", unpaidCount);
                    req.setAttribute("completedCount", completedCount);
                    req.getRequestDispatcher("/WEB-INF/views/customer/dashboard.jsp").forward(req, resp);
                }
                case "/pesanan" -> req.getRequestDispatcher("/WEB-INF/views/customer/orders.jsp").forward(req, resp);
                case "/pesanan/buat" -> {
                    req.setAttribute("services", SwashConfig.SERVICE_NAMES);
                    req.setAttribute("servicePrices", SwashConfig.SERVICE_PRICES);
                    req.setAttribute("pickupSlots", SwashConfig.PICKUP_SLOTS);
                    req.getRequestDispatcher("/WEB-INF/views/customer/order-create.jsp").forward(req, resp);
                }
                case "/pesanan/detail" -> {
                    int id = parseInt(req.getParameter("id"));
                    Order order = orderDAO.findById(id);
                    if (order == null || order.getCustomerId() != user.getId()) {
                        resp.sendRedirect(req.getContextPath() + "/customer/pesanan");
                        return;
                    }
                    req.setAttribute("order", order);
                    req.getRequestDispatcher("/WEB-INF/views/customer/order-detail.jsp").forward(req, resp);
                }
                case "/jadwal-pickup" -> req.getRequestDispatcher("/WEB-INF/views/customer/schedule.jsp").forward(req, resp);
                case "/pembayaran" -> {
                    List<Order> unpaid = orders.stream()
                            .filter(o -> "menunggu_pembayaran".equals(o.getStatus()) || "review".equals(o.getPaymentState()) || "rejected".equals(o.getPaymentState()))
                            .filter(o -> !"paid".equals(o.getPaymentState()))
                            .toList();
                    List<Order> paid = orders.stream()
                            .filter(o -> "paid".equals(o.getPaymentState()) || o.getPaidAt() != null)
                            .toList();
                    req.setAttribute("unpaid", unpaid);
                    req.setAttribute("paid", paid);
                    req.setAttribute("bills", unpaid);
                    req.getRequestDispatcher("/WEB-INF/views/customer/payments.jsp").forward(req, resp);
                }
                case "/profil" -> req.getRequestDispatcher("/WEB-INF/views/customer/profile.jsp").forward(req, resp);
                default -> resp.sendRedirect(req.getContextPath() + "/customer/dashboard");
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User user = requireCustomer(req, resp);
        if (user == null) return;

        String path = req.getPathInfo();
        if (path == null) path = "";
        HttpSession session = req.getSession();

        try {
            switch (path) {
                case "/pesanan/buat" -> {
                    String service = req.getParameter("service");
                    String deliveryType = req.getParameter("delivery_type");
                    if (deliveryType == null || deliveryType.isBlank()) deliveryType = "antar_jemput";
                    String addressType = req.getParameter("address_type");
                    if (addressType == null || addressType.isBlank()) addressType = "profil";

                    String otherAddr = req.getParameter("address_other");
                    if (otherAddr == null || otherAddr.isBlank()) {
                        otherAddr = req.getParameter("address");
                    }
                    String address = "profil".equals(addressType) && user.getAddress() != null && !user.getAddress().isBlank()
                            ? user.getAddress() : otherAddr;
                    String pickupDate = req.getParameter("pickup_date");
                    String pickupTime = req.getParameter("pickup_time");

                    if (address == null || address.isBlank()) {
                        address = SwashConfig.OUTLET_ADDRESS;
                    }
                    orderDAO.createOnlineOrder(user.getId(), service, deliveryType, addressType, address, pickupDate, pickupTime);
                    session.setAttribute("flashSuccess", "Pesanan berhasil dibuat.");
                    resp.sendRedirect(req.getContextPath() + "/customer/pesanan");
                }
                case "/pembayaran/bayar" -> {
                    int orderId = parseInt(req.getParameter("order_id"));
                    Order order = orderDAO.findById(orderId);
                    if (order != null && order.getCustomerId() == user.getId()) {
                        String method = req.getParameter("payment_method");
                        String sender = req.getParameter("sender_name");
                        if (sender == null || sender.isBlank()) sender = req.getParameter("payment_sender");
                        String note = req.getParameter("note");
                        if (note == null || note.isBlank()) note = req.getParameter("payment_note");

                        Pembayaran pembayaran = Pembayaran.fromMethod(method);
                        if (!pembayaran.validasi(order.getTagihanObj(), sender)) {
                            session.setAttribute("flashError", pembayaran.getPesanError());
                        } else {
                            String proofPath = saveProofFile(req, orderId);
                            orderDAO.submitPayment(orderId, pembayaran.getKodeMetode(), sender, note, proofPath);
                            session.setAttribute("flashSuccess", pembayaran.proses(order));
                        }
                    }
                    resp.sendRedirect(req.getContextPath() + "/customer/pembayaran");
                }
                case "/profil/update" -> {
                    String name = req.getParameter("name");
                    String email = req.getParameter("email");
                    String phone = req.getParameter("phone");
                    String address = req.getParameter("address");
                    userDAO.updateProfile(user.getId(), name, email, phone, address, null, null);
                    session.setAttribute("user", userDAO.findById(user.getId()));
                    session.setAttribute("flashSuccess", "Profil berhasil diperbarui.");
                    resp.sendRedirect(req.getContextPath() + "/customer/profil");
                }
                case "/profil/password" -> {
                    String current = req.getParameter("current_password");
                    String newPass = req.getParameter("password");
                    String confirm = req.getParameter("password_confirmation");
                    if (!DBConnection.verifyPassword(current, user.getPassword())) {
                        session.setAttribute("flashError", "Password saat ini salah.");
                    } else if (newPass == null || newPass.length() < 6 || !newPass.equals(confirm)) {
                        session.setAttribute("flashError", "Password baru minimal 6 karakter dan harus cocok.");
                    } else {
                        userDAO.updatePassword(user.getId(), newPass);
                        session.setAttribute("user", userDAO.findById(user.getId()));
                        session.setAttribute("flashSuccess", "Password berhasil diubah.");
                    }
                    resp.sendRedirect(req.getContextPath() + "/customer/profil");
                }
                case "/akun/hapus" -> {
                    String pwd = req.getParameter("password");
                    if (pwd != null && !pwd.isEmpty() && !DBConnection.verifyPassword(pwd, user.getPassword())) {
                        session.setAttribute("flashError", "Password salah. Akun tidak dihapus.");
                        resp.sendRedirect(req.getContextPath() + "/customer/profil");
                        return;
                    }
                    userDAO.deleteUser(user.getId());
                    session.invalidate();
                    resp.sendRedirect(req.getContextPath() + "/login");
                }
                default -> resp.sendRedirect(req.getContextPath() + "/customer/dashboard");
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    private String saveProofFile(HttpServletRequest req, int orderId) {
        try {
            String ct = req.getContentType();
            if (ct == null || !ct.toLowerCase().startsWith("multipart/")) return null;
            Part part = req.getPart("proof");
            if (part == null || part.getSize() <= 0) return null;
            String submitted = part.getSubmittedFileName();
            String ext = ".jpg";
            if (submitted != null && submitted.lastIndexOf('.') >= 0) {
                ext = submitted.substring(submitted.lastIndexOf('.')).replaceAll("[^a-zA-Z0-9.]", "");
            }
            String fileName = "proof_" + orderId + "_" + System.currentTimeMillis() + ext;
            String realUploads = getServletContext().getRealPath("/uploads/proofs");
            if (realUploads != null) {
                File dir = new File(realUploads);
                dir.mkdirs();
                File dest = new File(dir, fileName);
                try (InputStream in = part.getInputStream()) {
                    Files.copy(in, dest.toPath(), StandardCopyOption.REPLACE_EXISTING);
                }
                return "uploads/proofs/" + fileName;
            }
            return fileName;
        } catch (Exception e) {
            return null;
        }
    }

    private int parseInt(String val) {
        try { return Integer.parseInt(val); } catch (Exception e) { return 0; }
    }
}
