package swash.servlet;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import swash.dao.OrderDAO;
import swash.dao.UserDAO;
import swash.pesanan.Order;
import swash.driver.Tugas;
import swash.profil.User;

@WebServlet(urlPatterns = {"/driver/*"})
public class DriverServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final UserDAO userDAO = new UserDAO();

    private User requireDriver(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !(session.getAttribute("user") instanceof User u)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return null;
        }
        if (!u.isDriver()) {
            resp.sendRedirect(req.getContextPath() + u.getDashboardUrl());
            return null;
        }
        return u;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User driver = requireDriver(req, resp);
        if (driver == null) return;

        String path = req.getPathInfo();
        if (path == null || "/".equals(path)) path = "/dashboard";

        try {
            List<Order> tasks = orderDAO.findByDriverId(driver.getId());
            req.setAttribute("tasks", tasks);

            switch (path) {
                case "/dashboard" -> {
                    long pickupCount = tasks.stream().filter(o -> "menunggu_pickup".equals(o.getStatus()) || "menunggu_konfirmasi".equals(o.getStatus())).count();
                    long deliverCount = tasks.stream().filter(o -> "diantar".equals(o.getStatus())).count();
                    long doneCount = tasks.stream().filter(o -> "selesai".equals(o.getStatus())).count();
                    req.setAttribute("pickupCount", pickupCount);
                    req.setAttribute("deliverCount", deliverCount);
                    req.setAttribute("doneCount", doneCount);
                    req.getRequestDispatcher("/WEB-INF/views/driver/dashboard.jsp").forward(req, resp);
                }
                case "/peta" -> req.getRequestDispatcher("/WEB-INF/views/driver/map.jsp").forward(req, resp);
                case "/tugas" -> {
                    int id = parseInt(req.getParameter("id"));
                    Order task = orderDAO.findById(id);
                    if (task == null) {
                        resp.sendRedirect(req.getContextPath() + "/driver/dashboard");
                        return;
                    }
                    req.setAttribute("task", task);
                    req.getRequestDispatcher("/WEB-INF/views/driver/show.jsp").forward(req, resp);
                }
                case "/profil" -> req.getRequestDispatcher("/WEB-INF/views/driver/profile.jsp").forward(req, resp);
                case "/pengaturan" -> req.getRequestDispatcher("/WEB-INF/views/driver/settings.jsp").forward(req, resp);
                default -> resp.sendRedirect(req.getContextPath() + "/driver/dashboard");
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User driver = requireDriver(req, resp);
        if (driver == null) return;

        String path = req.getPathInfo();
        if (path == null) path = "";
        HttpSession session = req.getSession();

        try {
            switch (path) {
                case "/lokasi" -> {
                    resp.setContentType("application/json; charset=UTF-8");
                    resp.getWriter().write("{\"ok\":true}");
                }
                case "/tugas/berat" -> {
                    int id = parseInt(req.getParameter("order_id"));
                    double weight = parseDouble(req.getParameter("weight"));
                    Order task = orderDAO.findById(id);
                    if (task != null && weight > 0) {
                        orderDAO.updateDriverWeight(id, driver.getId(), weight, task.getService());
                        session.setAttribute("flashSuccess", "Berat cucian (" + weight + " kg) berhasil disimpan.");
                    }
                    resp.sendRedirect(req.getContextPath() + "/driver/tugas?id=" + id);
                }
                case "/tugas/status" -> {
                    int id = parseInt(req.getParameter("order_id"));
                    String status = req.getParameter("status");
                    Order task = orderDAO.findById(id);
                    if (task != null && status != null && !status.isBlank()) {
                        Tugas tugas = Tugas.fromOrder(task);
                        String mapped = tugas.mapStatusAksi(status);
                        orderDAO.updateStatus(id, mapped);
                        session.setAttribute("flashSuccess", "Status tugas " + tugas.getLabelJenis() + " berhasil diperbarui.");
                    }
                    resp.sendRedirect(req.getContextPath() + "/driver/tugas?id=" + id);
                }
                case "/profil/update" -> {
                    userDAO.updateProfile(
                        driver.getId(),
                        req.getParameter("name"),
                        req.getParameter("email"),
                        req.getParameter("phone"),
                        req.getParameter("address"),
                        req.getParameter("vehicle"),
                        req.getParameter("plate")
                    );
                    session.setAttribute("user", userDAO.findById(driver.getId()));
                    session.setAttribute("flashSuccess", "Profil driver berhasil diperbarui.");
                    resp.sendRedirect(req.getContextPath() + "/driver/profil");
                }
                case "/akun/hapus" -> {
                    userDAO.deleteUser(driver.getId());
                    session.invalidate();
                    resp.sendRedirect(req.getContextPath() + "/login");
                }
                default -> resp.sendRedirect(req.getContextPath() + "/driver/dashboard");
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    private int parseInt(String val) {
        try { return Integer.parseInt(val); } catch (Exception e) { return 0; }
    }

    private double parseDouble(String val) {
        try { return Double.parseDouble(val); } catch (Exception e) { return 0; }
    }
}
