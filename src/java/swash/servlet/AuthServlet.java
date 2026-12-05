package swash.servlet;

import java.io.IOException;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import swash.dao.UserDAO;
import swash.profil.User;

@WebServlet(urlPatterns = {"/login", "/register", "/logout"})
public class AuthServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String path = req.getServletPath();

        if ("/logout".equals(path)) {
            HttpSession session = req.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") instanceof User u) {
            resp.sendRedirect(req.getContextPath() + u.getDashboardUrl());
            return;
        }

        req.setAttribute("startRegister", "/register".equals(path));
        req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String path = req.getServletPath();

        if ("/logout".equals(path)) {
            HttpSession session = req.getSession(false);
            if (session != null) session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        if ("/register".equals(path)) {
            handleRegister(req, resp);
            return;
        }

        handleLogin(req, resp);
    }

    private void handleLogin(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        try {
            User user = userDAO.authenticate(email, password);
            if (user == null) {
                req.setAttribute("error", "Email atau password salah.");
                req.setAttribute("oldEmail", email);
                req.setAttribute("startRegister", false);
                req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, resp);
                return;
            }
            HttpSession session = req.getSession(true);
            session.setAttribute("user", user);
            resp.sendRedirect(req.getContextPath() + user.getDashboardUrl());
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    private void handleRegister(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String name = trim(req.getParameter("name"));
        String email = trim(req.getParameter("email"));
        String phone = trim(req.getParameter("phone"));
        String address = trim(req.getParameter("address"));
        String password = req.getParameter("password");
        String confirm = req.getParameter("password_confirmation");

        String error = null;
        if (name.isEmpty() || email.isEmpty() || password == null || password.isEmpty()) {
            error = "Nama, email, dan password wajib diisi.";
        } else if (password.length() < 6) {
            error = "Password minimal 6 karakter.";
        } else if (!password.equals(confirm)) {
            error = "Konfirmasi password tidak cocok.";
        }

        try {
            if (error == null && userDAO.findByEmail(email) != null) {
                error = "Email sudah terdaftar.";
            }

            if (error != null) {
                req.setAttribute("registerError", error);
                req.setAttribute("oldName", name);
                req.setAttribute("oldEmail", email);
                req.setAttribute("startRegister", true);
                req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, resp);
                return;
            }

            User user = userDAO.createCustomer(name, email, password, phone, address);
            HttpSession session = req.getSession(true);
            session.setAttribute("user", user);
            resp.sendRedirect(req.getContextPath() + user.getDashboardUrl());
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
