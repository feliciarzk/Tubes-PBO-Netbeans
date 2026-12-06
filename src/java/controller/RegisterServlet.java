package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import profil.User;
import repository.UserRepository;
import util.Web;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = Web.user(req);
        if (u != null) {
            Web.arahkan(req, resp, u.getDashboardUrl());
            return;
        }
        Web.tampil(req, resp, "register.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String error = UserRepository.registerCustomer(
                req.getParameter("nama"), req.getParameter("email"), req.getParameter("phone"),
                req.getParameter("password"), req.getParameter("konfirmasi"),
                req.getParameter("jalan"), req.getParameter("kota"));
        if (error != null) {
            Web.gagal(req, error);
            Web.arahkan(req, resp, "/register");
            return;
        }
        Web.sukses(req, "Registrasi berhasil, silakan login");
        Web.arahkan(req, resp, "/login");
    }
}
