package util;

import java.util.Date;
import pesanan.Pesanan;
import pesanan.StatusPesanan;

/** Bantuan tampilan untuk halaman JSP. */
public class Ui {
    private static final String[] KELAS = {"status-scheduled", "status-waiting", "status-payment",
            "status-processing", "status-delivery", "status-complete"};
    private static final String[] LABEL = {"Menunggu pickup", "Menunggu verifikasi", "Menunggu pembayaran",
            "Diproses", "Sedang diantar", "Selesai"};

    public static final String[] TAHAP = {"Dipesan", "Dijadwalkan", "Penjemputan", "Pembayaran",
            "Diproses", "Pengantaran", "Selesai"};

    public static int tahap(Pesanan p) {
        switch (p.getStatus()) {
            case MENUNGGU_PICKUP:
                for (driver.Tugas t : p.getDaftarTugas()) {
                    if (t instanceof driver.TugasJemput) {
                        return "ditugaskan".equals(t.getStatus()) ? 1 : 2;
                    }
                }
                return 0;
            case MENUNGGU_KONFIRMASI:
                return 2;
            case MENUNGGU_PEMBAYARAN:
                return 3;
            case DIPROSES:
                return 4;
            case DIANTAR:
                return 5;
            default:
                return TAHAP.length;
        }
    }

    public static String metode(pembayaran.Tagihan t) {
        if (t == null) {
            return "-";
        }
        for (String r : t.getRiwayat()) {
            String[] bagian = r.split(" \\| ");
            if (bagian.length == 3 && "berhasil".equals(bagian[2])) {
                return bagian[1];
            }
        }
        return "-";
    }

    public static String kelas(Pesanan p) {
        return p.isDibatalkan() ? "status-late" : KELAS[p.getStatus().ordinal()];
    }

    public static String label(Pesanan p) {
        return p.isDibatalkan() ? "Dibatalkan" : label(p.getStatus());
    }

    public static String label(StatusPesanan s) {
        return LABEL[s.ordinal()];
    }

    /** Target tiba = 1 hari setelah pembayaran berhasil, null kalau belum dibayar. */
    public static Date target(Pesanan p) {
        if (p.isDibatalkan() || p.getTagihan() == null || p.getTagihan().getWaktuBayar() == null) {
            return null;
        }
        return new Date(p.getTagihan().getWaktuBayar().getTime() + 24L * 60 * 60 * 1000);
    }

    public static boolean telat(Pesanan p) {
        Date t = target(p);
        return t != null && p.getStatus() != StatusPesanan.SELESAI && new Date().after(t);
    }

    /** Pesanan yang menunggu keputusan admin: konfirmasi atau verifikasi berat. */
    public static boolean perluTindakan(Pesanan p) {
        return !p.isDibatalkan() && (p.perluKonfirmasi() || p.getStatus() == StatusPesanan.MENUNGGU_KONFIRMASI);
    }

    public static String aksiAdmin(Pesanan p) {
        if (p.perluKonfirmasi()) {
            return "ACC & Atur Jam";
        }
        return "Verifikasi Berat";
    }

    public static String labelAdmin(Pesanan p) {
        if (p.isDibatalkan()) {
            return "Dibatalkan";
        }
        if (p.perluKonfirmasi()) {
            return "Perlu Konfirmasi";
        }
        switch (p.getStatus()) {
            case MENUNGGU_PICKUP: return "Menunggu Pickup";
            case MENUNGGU_KONFIRMASI: return "Perlu Verifikasi";
            case MENUNGGU_PEMBAYARAN: return "Menunggu Pembayaran";
            case DIPROSES: return "Diproses";
            case DIANTAR: return "Sedang Diantar";
            default: return "Selesai";
        }
    }

    public static String kelasAdmin(Pesanan p) {
        return perluTindakan(p) ? "status-waiting" : kelas(p);
    }

    public static boolean butuhJemput(Pesanan p) {
        return !p.isDibatalkan() && !p.perluKonfirmasi() && p.getStatus() == StatusPesanan.MENUNGGU_PICKUP
                && !p.punyaTugas(driver.TugasJemput.class);
    }

    public static boolean butuhAntar(Pesanan p) {
        return !p.isDibatalkan() && p.getStatus() == StatusPesanan.DIPROSES
                && !Pesanan.AMBIL_SENDIRI.equals(p.getTipeAntar()) && !p.punyaTugas(driver.TugasAntar.class);
    }

    public static String jenis(Pesanan p) {
        if (Pesanan.ANTAR_JEMPUT.equals(p.getTipeAntar())) {
            return "Antar jemput";
        }
        return Pesanan.ANTAR_SAJA.equals(p.getTipeAntar()) ? "Antar saja" : "Ambil di toko";
    }

    /** Rp4,8 jt atau Rp37,5 rb. */
    public static String rpSingkat(double nilai) {
        if (nilai < 1000) {
            return "Rp" + Math.round(nilai);
        }
        boolean juta = nilai >= 1_000_000;
        java.text.DecimalFormat f = new java.text.DecimalFormat("0.#",
                java.text.DecimalFormatSymbols.getInstance(new java.util.Locale("id", "ID")));
        return "Rp" + f.format(nilai / (juta ? 1_000_000 : 1000)) + (juta ? " jt" : " rb");
    }

    /** Tugas jemput/antar yang driver-nya sedang di jalan, null kalau tidak ada. */
    public static driver.Tugas tugasJalan(Pesanan p) {
        if (p.isDibatalkan()) {
            return null;
        }
        for (driver.Tugas t : p.getDaftarTugas()) {
            if ("berjalan".equals(t.getStatus())) {
                return t;
            }
        }
        return null;
    }

    /** Titik perkiraan di sekitar Surabaya untuk sebuah alamat (belum memakai geocoding). */
    public static driver.Lokasi lokasiAlamat(String alamat) {
        int h = alamat.hashCode();
        return new driver.Lokasi(-7.2900 + (((h & 0xFF) - 128) / 128.0) * 0.03,
                112.7350 + ((((h >> 8) & 0xFF) - 128) / 128.0) * 0.03);
    }

    /** Satu penanda peta dalam bentuk JSON. */
    public static String titik(driver.Lokasi l, String jenis, String label) {
        StringBuilder teks = new StringBuilder();
        for (char c : label.toCharArray()) {
            if (c == '"' || c == '\\') {
                teks.append('\\').append(c);
            } else {
                teks.append(c < 32 ? ' ' : c);
            }
        }
        return "{\"lat\":" + l.getLat() + ",\"lng\":" + l.getLng() + ",\"jenis\":\"" + jenis
                + "\",\"label\":\"" + teks + "\"}";
    }

    /** "1 hari 2 jam" sejak waktu tertentu. */
    public static String selisih(Date sejak) {
        long menit = Math.max(0, (System.currentTimeMillis() - sejak.getTime()) / 60000);
        if (menit >= 1440) {
            return menit / 1440 + " hari " + menit % 1440 / 60 + " jam";
        }
        return menit >= 60 ? menit / 60 + " jam " + menit % 60 + " menit" : menit + " menit";
    }

    public static String inisial(String nama) {
        return nama == null || nama.isEmpty() ? "?" : nama.substring(0, 1).toUpperCase();
    }

    /** Nomor untuk tautan wa.me (08xx menjadi 628xx). */
    public static String wa(String phone) {
        String n = phone == null ? "" : phone.replaceAll("[^0-9]", "");
        return n.startsWith("0") ? "62" + n.substring(1) : n;
    }
}
