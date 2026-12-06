package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import pesanan.JadwalPickup;
import pesanan.Layanan;
import pesanan.Pesanan;
import profil.Alamat;
import profil.Customer;
import repository.LayananRepository;
import repository.PesananRepository;
import util.Web;

@WebServlet(urlPatterns = {"/customer/pesanan", "/customer/pesanan/baru",
        "/customer/pesanan/detail", "/customer/pesanan/batal", "/customer/antar-jemput"})
public class PesananServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!Web.izinkan(req, resp, Customer.class)) {
            return;
        }
        Customer c = (Customer) Web.user(req);
        String path = req.getServletPath();
        if (path.equals("/customer/pesanan/baru")) {
            req.setAttribute("layananList", LayananRepository.findAll());
            Web.tampil(req, resp, "customer/pesanan_form.jsp");
        } else if (path.equals("/customer/antar-jemput")) {
            req.setAttribute("pesananList", PesananRepository.findByCustomer(c));
            Web.tampil(req, resp, "customer/antar_jemput.jsp");
        } else if (path.equals("/customer/pesanan/detail")) {
            Pesanan p = PesananRepository.findByKode(req.getParameter("kode"));
            if (p == null || p.getCustomer() != c) {
                Web.gagal(req, "Pesanan tidak ditemukan");
                Web.arahkan(req, resp, "/customer/pesanan");
                return;
            }
            req.setAttribute("pesanan", p);
            Web.tampil(req, resp, "customer/pesanan_detail.jsp");
        } else {
            req.setAttribute("pesananList", PesananRepository.findByCustomer(c));
            Web.tampil(req, resp, "customer/pesanan_list.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!Web.izinkan(req, resp, Customer.class)) {
            return;
        }
        Customer c = (Customer) Web.user(req);
        if (req.getServletPath().equals("/customer/pesanan/baru")) {
            buat(req, resp, c);
        } else if (req.getServletPath().equals("/customer/pesanan/batal")) {
            batal(req, resp, c);
        } else {
            Web.arahkan(req, resp, "/customer/pesanan");
        }
    }

    private void buat(HttpServletRequest req, HttpServletResponse resp, Customer c) throws IOException {
        try {
            Layanan layanan = LayananRepository.findByKode(req.getParameter("layanan"));
            if (layanan == null) {
                throw new IllegalArgumentException("Layanan wajib dipilih");
            }
            SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd");
            format.setLenient(false);
            Date tanggal = format.parse(req.getParameter("tanggal"));
            Alamat alamat = "lain".equals(req.getParameter("alamatMode"))
                    ? new Alamat(req.getParameter("jalan"), req.getParameter("kota"))
                    : c.getAlamatProfil();
            Pesanan p = new Pesanan(c, layanan, new JadwalPickup(tanggal, req.getParameter("slot")),
                    alamat, req.getParameter("tipeAntar"));
            PesananRepository.tambah(p);
            Web.sukses(req, "Pesanan " + p.getKode() + " berhasil dibuat");
            Web.arahkan(req, resp, "/customer/pesanan/detail?kode=" + p.getKode());
        } catch (ParseException | NullPointerException e) {
            Web.gagal(req, "Tanggal pickup tidak valid");
            Web.arahkan(req, resp, "/customer/pesanan/baru");
        } catch (IllegalArgumentException e) {
            Web.gagal(req, e.getMessage());
            Web.arahkan(req, resp, "/customer/pesanan/baru");
        }
    }

    private void batal(HttpServletRequest req, HttpServletResponse resp, Customer c) throws IOException {
        Pesanan p = PesananRepository.findByKode(req.getParameter("kode"));
        if (p == null || p.getCustomer() != c) {
            Web.gagal(req, "Pesanan tidak ditemukan");
        } else {
            try {
                p.batalkan();
                Web.sukses(req, "Pesanan " + p.getKode() + " dibatalkan");
            } catch (IllegalStateException e) {
                Web.gagal(req, e.getMessage());
            }
        }
        Web.arahkan(req, resp, "/customer/pesanan");
    }
}
