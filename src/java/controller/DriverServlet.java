package controller;

import driver.Tugas;
import driver.TugasAntar;
import driver.TugasJemput;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import profil.Driver;
import util.Web;

@WebServlet(urlPatterns = {"/driver/tugas", "/driver/tugas/aksi", "/driver/lokasi", "/driver/peta", "/driver/pengaturan"})
public class DriverServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!Web.izinkan(req, resp, Driver.class)) {
            return;
        }
        Driver d = (Driver) Web.user(req);
        req.setAttribute("tugasList", d.getDaftarTugas());
        String path = req.getServletPath();
        if (path.equals("/driver/peta")) {
            Web.tampil(req, resp, "driver/peta.jsp");
        } else if (path.equals("/driver/pengaturan")) {
            Web.tampil(req, resp, "driver/pengaturan.jsp");
        } else {
            Web.tampil(req, resp, "driver/tugas.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!Web.izinkan(req, resp, Driver.class)) {
            return;
        }
        Driver d = (Driver) Web.user(req);
        if (req.getServletPath().equals("/driver/lokasi")) {
            double lat = Web.angka(req.getParameter("lat"));
            double lng = Web.angka(req.getParameter("lng"));
            try {
                if (Double.isNaN(lat) || Double.isNaN(lng)) {
                    throw new IllegalArgumentException("Koordinat harus berupa angka");
                }
                d.updateLokasi(lat, lng);
                resp.setStatus(HttpServletResponse.SC_NO_CONTENT);
            } catch (IllegalArgumentException e) {
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            }
            return;
        }
        try {
            proses(req, d);
        } catch (IllegalArgumentException | IllegalStateException e) {
            Web.gagal(req, e.getMessage());
        }
        Web.arahkan(req, resp, "/driver/tugas");
    }

    private void proses(HttpServletRequest req, Driver d) {
        int id = Web.bulat(req.getParameter("id"));
        Tugas tugas = null;
        for (Tugas t : d.getDaftarTugas()) {
            if (t.getId() == id) {
                tugas = t;
            }
        }
        if (tugas == null) {
            throw new IllegalArgumentException("Tugas tidak ditemukan");
        }
        String aksi = req.getParameter("aksi");
        if ("mulai".equals(aksi)) {
            tugas.jalankan();
            Web.sukses(req, "Tugas " + tugas.getJenis().toLowerCase() + " dimulai");
        } else if ("berat".equals(aksi) && tugas instanceof TugasJemput) {
            double berat = Web.angka(req.getParameter("berat"));
            if (Double.isNaN(berat)) {
                throw new IllegalArgumentException("Berat harus berupa angka");
            }
            ((TugasJemput) tugas).inputBerat(berat);
            Web.sukses(req, "Berat tersimpan, menunggu konfirmasi admin");
        } else if ("terima".equals(aksi) && tugas instanceof TugasAntar) {
            ((TugasAntar) tugas).konfirmasiTerima(req.getParameter("penerima"));
            Web.sukses(req, "Cucian diterima, pesanan selesai");
        } else {
            throw new IllegalArgumentException("Aksi tidak dikenal");
        }
    }
}
