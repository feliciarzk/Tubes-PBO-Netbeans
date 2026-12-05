package swash.config;

import java.text.NumberFormat;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

public final class SwashConfig {

    public static final Map<String, String> SERVICE_NAMES = new LinkedHashMap<>();
    public static final Map<String, Integer> SERVICE_PRICES = new LinkedHashMap<>();
    public static final Map<String, String> STATUS_LABELS = new LinkedHashMap<>();
    public static final Map<String, String> PAYMENT_METHODS = new LinkedHashMap<>();
    public static final List<String> PICKUP_SLOTS = List.of(
        "09.00 - 11.00",
        "13.00 - 15.00",
        "16.00 - 18.00"
    );

    public static final String BANK_NAME = "BCA";
    public static final String BANK_NUMBER = "1234567890";
    public static final String BANK_HOLDER = "SWASH Laundry";

    public static final String OUTLET_NAME = "Outlet SWASH";
    public static final String OUTLET_ADDRESS = "Jl. Ketintang Madya No. 21, Ketintang, Gayungan, Surabaya 60231";
    public static final double OUTLET_LAT = -7.2900;
    public static final double OUTLET_LNG = 112.7340;

    static {
        SERVICE_NAMES.put("cuci_setrika", "Cuci & Setrika");
        SERVICE_NAMES.put("cuci_kering", "Cuci Kering");
        SERVICE_NAMES.put("setrika", "Setrika Saja");

        SERVICE_PRICES.put("cuci_setrika", 8000);
        SERVICE_PRICES.put("cuci_kering", 6000);
        SERVICE_PRICES.put("setrika", 5000);

        STATUS_LABELS.put("menunggu_pickup", "Menunggu pickup");
        STATUS_LABELS.put("menunggu_konfirmasi", "Menunggu konfirmasi admin");
        STATUS_LABELS.put("menunggu_pembayaran", "Menunggu pembayaran");
        STATUS_LABELS.put("diproses", "Diproses");
        STATUS_LABELS.put("diantar", "Diantar");
        STATUS_LABELS.put("selesai", "Selesai");
        STATUS_LABELS.put("ditolak", "Ditolak");

        PAYMENT_METHODS.put("transfer", "Transfer bank");
        PAYMENT_METHODS.put("qris", "QRIS");
        PAYMENT_METHODS.put("tunai", "Tunai");
    }

    private SwashConfig() {}

    public static String getServiceName(String service) {
        if (service == null) return "-";
        return SERVICE_NAMES.getOrDefault(service, service);
    }

    public static int getServicePrice(String service) {
        if (service == null) return 0;
        return SERVICE_PRICES.getOrDefault(service, 0);
    }

    public static String getStatusLabel(String status) {
        if (status == null) return "-";
        return STATUS_LABELS.getOrDefault(status, status);
    }

    public static String getPaymentMethodLabel(String method) {
        if (method == null || method.isEmpty()) return "-";
        return PAYMENT_METHODS.getOrDefault(method, method);
    }

    public static String formatRupiah(long amount) {
        NumberFormat nf = NumberFormat.getInstance(Locale.forLanguageTag("id-ID"));
        return "Rp" + nf.format(amount);
    }
}
