package util;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import profil.User;

public class Web {
    public static User user(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        return session == null ? null : (User) session.getAttribute("user");
    }

    public static boolean izinkan(HttpServletRequest req, HttpServletResponse resp,
                                  Class<? extends User> peran) throws IOException {
        User u = user(req);
        if (u == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return false;
        }
        if (!peran.isInstance(u)) {
            resp.sendRedirect(req.getContextPath() + u.getDashboardUrl());
            return false;
        }
        return true;
    }

    public static void tampil(HttpServletRequest req, HttpServletResponse resp, String view)
            throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/views/" + view).forward(req, resp);
    }

    public static void arahkan(HttpServletRequest req, HttpServletResponse resp, String path)
            throws IOException {
        resp.sendRedirect(req.getContextPath() + path);
    }

    public static void sukses(HttpServletRequest req, String pesan) {
        req.getSession().setAttribute("flashOk", pesan);
    }

    public static void gagal(HttpServletRequest req, String pesan) {
        req.getSession().setAttribute("flashErr", pesan);
    }

    public static double angka(String s) {
        if (s == null) {
            return Double.NaN;
        }
        try {
            return Double.parseDouble(s.trim().replace(',', '.'));
        } catch (NumberFormatException e) {
            return Double.NaN;
        }
    }

    public static int bulat(String s) {
        try {
            return Integer.parseInt(s.trim());
        } catch (Exception e) {
            return -1;
        }
    }
}
