package swash.driver;

import swash.config.SwashConfig;

public class Lokasi {
    private final double lat;
    private final double lng;

    public Lokasi(Double lat, Double lng) {
        this.lat = lat != null ? lat : SwashConfig.OUTLET_LAT;
        this.lng = lng != null ? lng : SwashConfig.OUTLET_LNG;
    }

    public double getLat() { return lat; }
    public double getLng() { return lng; }

    public String getGoogleMapsUrl() {
        return "https://www.google.com/maps/dir/?api=1&destination=" + lat + "," + lng;
    }
}
