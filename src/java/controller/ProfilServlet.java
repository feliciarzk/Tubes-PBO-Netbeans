package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import pesanan.Pesanan;
import pesanan.StatusPesanan;
import profil.Alamat;
import profil.Customer;
import profil.User;
import repository.PesananRepository;
import repository.UserRepository;
import util.Web;

@WebServlet("/profil")
public class ProfilServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (Web.user(req) == null) {
            Web.arahkan(req, resp, "/login");
            return;
        }
        User user = Web.user(req);
        String folder = user instanceof Customer ? "customer" : user instanceof profil.Admin ? "admin" : "driver";
        Web.tampil(req, resp, folder + "/profil.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User u = Web.user(req);
        if (u == null) {
            Web.arahkan(req, resp, "/login");
            return;
        }
        String aksi = req.getParameter("aksi");
        try {
            if ("profil".equals(aksi)) {
                u.updateProfil(req.getParameter("nama"), req.getParameter("phone"));
                Web.sukses(req, "Profil diperbarui");
            } else if ("password".equals(aksi)) {
                String lama = req.getParameter("lama");
                String baru = req.getParameter("baru");
                if (!u.cekPassword(lama)) {
                    Web.gagal(req, "Password lama salah");
                } else if (baru == null || !baru.equals(req.getParameter("konfirmasi"))) {
                    Web.gagal(req, "Konfirmasi password tidak sama");
                } else if (!u.gantiPassword(lama, baru)) {
                    Web.gagal(req, "Password baru minimal 6 karakter");
                } else {
                    Web.sukses(req, "Password berhasil diganti");
                }
            } else if ("hapus".equals(aksi) && u instanceof Customer) {
                if (!u.cekPassword(req.getParameter("password"))) {
                    Web.gagal(req, "Password salah, akun tidak dihapus");
                } else if (adaPesananBerjalan((Customer) u)) {
                    Web.gagal(req, "Akun belum bisa dihapus karena masih ada pesanan berjalan");
                } else {
                    UserRepository.hapus(u);
                    req.getSession().invalidate();
                    Web.sukses(req, "Akun sudah dihapus");
                    Web.arahkan(req, resp, "/login");
                    return;
                }
            } else if ("alamat".equals(aksi) && u instanceof Customer) {
                ((Customer) u).ubahAlamat(new Alamat(req.getParameter("jalan"), req.getParameter("kota")));
                Web.sukses(req, "Alamat diperbarui");
            }
        } catch (IllegalArgumentException e) {
            Web.gagal(req, e.getMessage());
        }
        Web.arahkan(req, resp, "/profil");
    }

    private boolean adaPesananBerjalan(Customer c) {
        for (Pesanan p : PesananRepository.findByCustomer(c)) {
            if (!p.isDibatalkan() && p.getStatus() != StatusPesanan.SELESAI) {
                return true;
            }
        }
        return false;
    }
}
