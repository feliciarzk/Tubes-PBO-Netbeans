package controller;

import jakarta.servlet.ServletException;
import util.Xlsx;
import util.Ui;
import util.H;
import pembayaran.Tagihan;
import java.util.ArrayList;
import admin.Laporan;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import jakarta.servlet.ServletContext;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;
import java.util.List;
import pembayaran.Pembayaran;
import pembayaran.Qris;
import pesanan.Layanan;
import pesanan.Pesanan;
import profil.Admin;
import profil.Alamat;
import profil.Driver;
import profil.User;
import repository.LayananRepository;
import repository.PesananRepository;
import repository.UserRepository;
import util.Web;

@WebServlet(urlPatterns = {"/admin/pesanan", "/admin/pesanan/konfirmasi", "/admin/pesanan/tugaskan",
        "/admin/layanan", "/admin/layanan/tambah", "/admin/layanan/harga", "/admin/laporan",
        "/admin/jadwal", "/admin/driver", "/admin/pembayaran",
        "/admin/shift", "/admin/shift/buka", "/admin/shift/tutup",
        "/admin/driver/tambah", "/admin/driver/ubah", "/admin/driver/hapus",
        "/admin/pesanan/offline", "/admin/pesanan/lunas", "/admin/pesanan/serahkan",
        "/admin/pesanan/acc", "/admin/laporan/excel"})
public class AdminServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!Web.izinkan(req, resp, Admin.class)) {
            return;
        }
        Admin a = (Admin) Web.user(req);
        String path = req.getServletPath();
        if (path.equals("/admin/layanan")) {
            req.setAttribute("layananList", LayananRepository.findAll());
            Web.tampil(req, resp, "admin/layanan.jsp");
        } else if (path.equals("/admin/shift")) {
            Map<String, Object> shift = shiftHariIni(req.getServletContext());
            req.setAttribute("jamBuka", shift.get("buka"));
            req.setAttribute("jamTutup", shift.get("tutup"));
            req.setAttribute("dibukaOleh", shift.get("oleh"));
            req.setAttribute("pesananList", PesananRepository.findAll());
            Web.tampil(req, resp, "admin/shift.jsp");
        } else if (path.equals("/admin/laporan/excel")) {
            unduhExcel(req, resp, a);
        } else if (path.equals("/admin/laporan")) {
            String periode = periode(req);
            Date acuan = acuan(req);
            List<Pesanan> semua = PesananRepository.findAll();
            req.setAttribute("laporan", a.lihatLaporan("pesanan", periode, acuan, semua));
            req.setAttribute("pendapatan", a.lihatLaporan("pendapatan", periode, acuan, semua));
            req.setAttribute("acuan", acuan);
            req.setAttribute("driverList", UserRepository.drivers());
            Web.tampil(req, resp, "admin/laporan.jsp");
        } else {
            req.setAttribute("layananList", LayananRepository.findAll());
            req.setAttribute("pesananList", PesananRepository.findAll());
            req.setAttribute("driverList", UserRepository.drivers());
            // /admin/pesanan, /admin/jadwal, /admin/driver, /admin/pembayaran
            Web.tampil(req, resp, "admin/" + path.substring("/admin/".length()) + ".jsp");
        }
    }

    private String periode(HttpServletRequest req) {
        String periode = req.getParameter("periode");
        return periode == null || !periode.matches("hari|minggu|bulan|tahun") ? "bulan" : periode;
    }

    private Date acuan(HttpServletRequest req) {
        try {
            if (req.getParameter("tanggal") != null) {
                SimpleDateFormat f = new SimpleDateFormat("yyyy-MM-dd");
                f.setLenient(false);
                return f.parse(req.getParameter("tanggal"));
            }
        } catch (ParseException e) {
            // tanggal tidak valid: pakai hari ini
        }
        return new Date();
    }

    private void unduhExcel(HttpServletRequest req, HttpServletResponse resp, Admin a) throws IOException {
        Laporan laporan = a.lihatLaporan("pesanan", periode(req), acuan(req), PesananRepository.findAll());
        List<Object[]> baris = new ArrayList<>();
        baris.add(new Object[]{"Tanggal", "ID Pesanan", "Pelanggan", "Sumber", "Layanan", "Jenis",
                "Berat (kg)", "Total (Rp)", "Metode", "Pembayaran", "Status"});
        for (Pesanan p : laporan.getDaftarPesanan()) {
            Tagihan t = p.getTagihan();
            baris.add(new Object[]{H.tgl(p.getWaktuDibuat()), p.getKode(), p.getCustomer().getNama(), p.getSumber(),
                    p.getLayanan().getNama(), Ui.jenis(p), p.getBerat(), p.getHarga(),
                    t == null ? "-" : t.getMetode(), t != null && t.isLunas() ? "Lunas" : "Belum", Ui.labelAdmin(p)});
        }
        baris.add(new Object[]{"Total pendapatan lunas", "", "", "", "", "", "", laporan.hitungPendapatan()});
        resp.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        resp.setHeader("Content-Disposition", "attachment; filename=\"laporan-swash-" + laporan.getPeriode() + ".xlsx\"");
        Xlsx.tulis(resp.getOutputStream(), baris);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!Web.izinkan(req, resp, Admin.class)) {
            return;
        }
        Admin a = (Admin) Web.user(req);
        String path = req.getServletPath();
        String tujuan = path.startsWith("/admin/layanan") ? "/admin/layanan"
                : path.startsWith("/admin/pembayaran") ? "/admin/pembayaran"
                : path.startsWith("/admin/shift") ? "/admin/shift"
                : path.startsWith("/admin/driver") || "driver".equals(req.getParameter("kembali"))
                ? "/admin/driver" : "/admin/pesanan";
        try {
            if (path.equals("/admin/pesanan/acc")) {
                Pesanan p = cariPesanan(req);
                a.accJadwal(p, req.getParameter("slot"));
                Web.sukses(req, p.getKode() + " di-ACC, jam jemput " + H.slot(p.getJadwal().getSlot()));
            } else if (path.equals("/admin/pesanan/konfirmasi")) {
                a.konfirmasiPesanan(cariPesanan(req));
                Web.sukses(req, "Pesanan dikonfirmasi dan tagihan dibuat");
            } else if (path.equals("/admin/pesanan/tugaskan")) {
                User u = UserRepository.findByKode(req.getParameter("driver"));
                if (!(u instanceof Driver)) {
                    throw new IllegalArgumentException("Driver wajib dipilih");
                }
                a.tugaskanDriver(cariPesanan(req), (Driver) u);
                Web.sukses(req, "Tugas berhasil dibuat untuk " + u.getNama());
            } else if (path.equals("/admin/pesanan/offline")) {
                buatOffline(req, a);
            } else if (path.equals("/admin/pesanan/lunas")) {
                Pesanan p = cariPesanan(req);
                a.terimaPembayaranToko(p);
                Web.sukses(req, "Pembayaran " + p.getKode() + " diterima");
            } else if (path.equals("/admin/pesanan/serahkan")) {
                Pesanan p = cariPesanan(req);
                a.serahkanDiToko(p);
                Web.sukses(req, p.getKode() + " sudah diambil pelanggan");
            } else if (path.equals("/admin/driver/tambah")) {
                Driver d = UserRepository.tambahDriver(req.getParameter("nama"), req.getParameter("email"),
                        req.getParameter("phone"), req.getParameter("password"),
                        req.getParameter("kendaraan"), req.getParameter("plat"));
                Web.sukses(req, "Driver " + d.getNama() + " ditambahkan");
            } else if (path.equals("/admin/driver/ubah")) {
                Driver d = cariDriver(req);
                String nama = req.getParameter("nama");
                if (nama == null || nama.isBlank()) {
                    throw new IllegalArgumentException("Nama driver wajib diisi");
                }
                d.ubahKendaraan(req.getParameter("kendaraan"), req.getParameter("plat"));
                d.updateProfil(nama, req.getParameter("phone"));
                Web.sukses(req, "Data driver diperbarui");
            } else if (path.equals("/admin/driver/hapus")) {
                Driver d = cariDriver(req);
                UserRepository.hapus(d);
                Web.sukses(req, "Driver " + d.getNama() + " dihapus");
            } else if (path.equals("/admin/shift/buka")) {
                Map<String, Object> shift = shiftHariIni(req.getServletContext());
                if (shift.get("buka") != null) {
                    throw new IllegalStateException("Toko sudah dibuka hari ini");
                }
                shift.put("buka", new Date());
                shift.put("oleh", a.getNama());
                Web.sukses(req, "Toko dibuka, shift hari ini dimulai");
            } else if (path.equals("/admin/shift/tutup")) {
                Map<String, Object> shift = shiftHariIni(req.getServletContext());
                if (shift.get("buka") == null) {
                    throw new IllegalStateException("Toko belum dibuka");
                }
                if (shift.get("tutup") != null) {
                    throw new IllegalStateException("Toko sudah ditutup hari ini");
                }
                shift.put("tutup", new Date());
                Web.sukses(req, "Toko ditutup, laporan harian siap dicetak");
            } else if (path.equals("/admin/layanan/tambah")) {
                double harga = Web.angka(req.getParameter("harga"));
                Layanan l = a.tambahLayanan(req.getParameter("nama"), Double.isNaN(harga) ? 0 : harga);
                LayananRepository.tambah(l);
                Web.sukses(req, "Layanan " + l.getNama() + " ditambahkan");
            } else if (path.equals("/admin/layanan/harga")) {
                Layanan l = LayananRepository.findByKode(req.getParameter("kode"));
                if (l == null) {
                    throw new IllegalArgumentException("Layanan tidak ditemukan");
                }
                double harga = Web.angka(req.getParameter("harga"));
                a.ubahHargaLayanan(l, Double.isNaN(harga) ? 0 : harga);
                Web.sukses(req, "Harga " + l.getNama() + " diperbarui");
            }
        } catch (IllegalArgumentException | IllegalStateException e) {
            Web.gagal(req, e.getMessage());
        }
        Web.arahkan(req, resp, tujuan);
    }

    private void buatOffline(HttpServletRequest req, Admin a) {
        Layanan layanan = LayananRepository.findByKode(req.getParameter("layanan"));
        double berat = Web.angka(req.getParameter("berat"));
        String tipe = req.getParameter("tipeAntar");
        Alamat alamat = Pesanan.ANTAR_SAJA.equals(tipe)
                ? new Alamat(req.getParameter("jalan"), req.getParameter("kota"))
                : new Alamat("Ambil di toko", "SWASH");
        String metode = req.getParameter("metode");
        Pembayaran bayar = "qris".equals(metode) ? new Qris("SWASH-TOKO") : null;
        Pesanan p = a.buatPesananOffline(req.getParameter("nama"), req.getParameter("phone"), layanan,
                berat, tipe, alamat, bayar);
        PesananRepository.tambah(p);
        Web.sukses(req, "Pesanan offline " + p.getKode() + " ditambahkan");
    }

    private Map<String, Object> shiftHariIni(ServletContext app) {
        synchronized (app) {
            String hari = new SimpleDateFormat("yyyyMMdd").format(new Date());
            @SuppressWarnings("unchecked")
            Map<String, Object> shift = (Map<String, Object>) app.getAttribute("shiftHariIni");
            if (shift == null || !hari.equals(shift.get("hari"))) {
                shift = new HashMap<>();
                shift.put("hari", hari);
                app.setAttribute("shiftHariIni", shift);
            }
            return shift;
        }
    }

    private Driver cariDriver(HttpServletRequest req) {
        User u = UserRepository.findByKode(req.getParameter("kode"));
        if (!(u instanceof Driver)) {
            throw new IllegalArgumentException("Driver tidak ditemukan");
        }
        return (Driver) u;
    }

    private Pesanan cariPesanan(HttpServletRequest req) {
        Pesanan p = PesananRepository.findByKode(req.getParameter("kode"));
        if (p == null) {
            throw new IllegalArgumentException("Pesanan tidak ditemukan");
        }
        return p;
    }
}
