package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import profil.User;
import repository.UserRepository;
import util.Web;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = Web.user(req);
        if (u != null) {
            Web.arahkan(req, resp, u.getDashboardUrl());
            return;
        }
        Web.tampil(req, resp, "login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = UserRepository.authenticate(req.getParameter("email"), req.getParameter("password"));
        if (u == null) {
            Web.gagal(req, "Email atau password salah");
            Web.arahkan(req, resp, "/login");
            return;
        }
        HttpSession lama = req.getSession(false);
        if (lama != null) {
            lama.invalidate();
        }
        req.getSession(true).setAttribute("user", u);
        Web.arahkan(req, resp, u.getDashboardUrl());
    }
}
