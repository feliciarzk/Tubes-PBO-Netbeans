package util;

import java.text.DecimalFormat;
import java.text.DecimalFormatSymbols;
import java.text.SimpleDateFormat;
import java.util.Date;

public class H {
    public static String e(Object o) {
        if (o == null) {
            return "";
        }
        String s = String.valueOf(o);
        StringBuilder sb = new StringBuilder(s.length());
        for (char c : s.toCharArray()) {
            switch (c) {
                case '&': sb.append("&amp;"); break;
                case '<': sb.append("&lt;"); break;
                case '>': sb.append("&gt;"); break;
                case '"': sb.append("&quot;"); break;
                case '\'': sb.append("&#39;"); break;
                default: sb.append(c);
            }
        }
        return sb.toString();
    }

    public static String rp(double nilai) {
        if (nilai <= 0) {
            return "-";
        }
        DecimalFormatSymbols simbol = new DecimalFormatSymbols();
        simbol.setGroupingSeparator('.');
        simbol.setDecimalSeparator(',');
        return "Rp" + new DecimalFormat("#,##0", simbol).format(nilai);
    }

    public static String kg(double berat) {
        if (berat <= 0) {
            return "-";
        }
        DecimalFormatSymbols simbol = new DecimalFormatSymbols();
        simbol.setDecimalSeparator(',');
        return new DecimalFormat("0.##", simbol).format(berat) + " kg";
    }

    public static String tgl(Date d) {
        return d == null ? "-" : new SimpleDateFormat("dd/MM/yyyy").format(d);
    }

    public static String tglJam(Date d) {
        return d == null ? "-" : new SimpleDateFormat("dd/MM/yyyy HH:mm").format(d);
    }

    public static String slot(String slot) {
        return slot == null ? "-" : slot.replace("-", " \u2013 ");
    }

    public static String format(Date d, String pola) {
        return d == null ? "-" : new SimpleDateFormat(pola, new java.util.Locale("id", "ID")).format(d);
    }

    public static String badge(String label) {
        return "<span class=\"badge b-" + e(label).replace(' ', '-') + "\">" + e(label) + "</span>";
    }
}
