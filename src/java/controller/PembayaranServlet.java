package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import pembayaran.Pembayaran;
import pembayaran.Qris;
import pembayaran.Tagihan;
import pembayaran.TransferBank;
import pesanan.Pesanan;
import profil.Customer;
import repository.PesananRepository;
import util.Web;

@WebServlet(urlPatterns = {"/customer/tagihan", "/customer/tagihan/bayar"})
public class PembayaranServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!Web.izinkan(req, resp, Customer.class)) {
            return;
        }
        Customer c = (Customer) Web.user(req);
        if (req.getServletPath().equals("/customer/tagihan/bayar")) {
            Web.arahkan(req, resp, "/customer/tagihan");
            return;
        }
        List<Pesanan> bertagihan = new ArrayList<>();
        for (Pesanan p : PesananRepository.findByCustomer(c)) {
            if (p.getTagihan() != null) {
                bertagihan.add(p);
            }
        }
        req.setAttribute("pesananList", bertagihan);
        Web.tampil(req, resp, "customer/tagihan_list.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!Web.izinkan(req, resp, Customer.class)) {
            return;
        }
        Customer c = (Customer) Web.user(req);
        Pesanan p = ambil(req, c);
        if (p == null || p.getTagihan() == null) {
            Web.gagal(req, "Tagihan tidak ditemukan");
            Web.arahkan(req, resp, "/customer/tagihan");
            return;
        }
        Tagihan t = p.getTagihan();
        String metode = req.getParameter("metode") == null ? "" : req.getParameter("metode");
        Pembayaran pembayaran = null;
        if (metode.equals("transfer")) {
            pembayaran = new TransferBank(req.getParameter("noRekening"), req.getParameter("bank"));
        } else if (metode.equals("qris")) {
            pembayaran = new Qris("SWASH-QR-" + t.getId());
        }
        if (pembayaran == null) {
            Web.gagal(req, "Pilih metode pembayaran");
            Web.arahkan(req, resp, "/customer/tagihan");
            return;
        }
        if (t.bayar(pembayaran)) {
            Web.sukses(req, "Pembayaran " + p.getKode() + " berhasil, pesanan diproses");
        } else {
            Web.gagal(req, "Pembayaran gagal, periksa data metode pembayaran");
        }
        Web.arahkan(req, resp, "/customer/tagihan");
    }

    private Pesanan ambil(HttpServletRequest req, Customer c) {
        Pesanan p = PesananRepository.findByKode(req.getParameter("kode"));
        return p != null && p.getCustomer() == c ? p : null;
    }
}
