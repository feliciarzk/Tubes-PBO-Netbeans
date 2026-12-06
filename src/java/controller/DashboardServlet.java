package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import profil.Admin;
import profil.Customer;
import profil.Driver;
import profil.User;
import repository.PesananRepository;
import util.Web;

@WebServlet(urlPatterns = {"/admin/dashboard", "/driver/dashboard", "/customer/dashboard"})
public class DashboardServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = Web.user(req);
        if (u == null) {
            Web.arahkan(req, resp, "/login");
            return;
        }
        if (!req.getServletPath().equals(u.getDashboardUrl())) {
            Web.arahkan(req, resp, u.getDashboardUrl());
            return;
        }
        if (u instanceof Customer) {
            req.setAttribute("pesananList", PesananRepository.findByCustomer((Customer) u));
            Web.tampil(req, resp, "customer/dashboard.jsp");
        } else if (u instanceof Admin) {
            req.setAttribute("pesananList", PesananRepository.findAll());
            Web.tampil(req, resp, "admin/dashboard.jsp");
        } else if (u instanceof Driver) {
            req.setAttribute("tugasList", ((Driver) u).getDaftarTugas());
            Web.tampil(req, resp, "driver/dashboard.jsp");
        }
    }
}
