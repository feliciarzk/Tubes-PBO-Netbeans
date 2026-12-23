package driver;

import java.util.Date;

public class Lokasi {
    private double lat;
    private double lng;
    private Date updatedAt;

    public Lokasi(double lat, double lng) {
        update(lat, lng);
    }

    public void update(double lat, double lng) {
        if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
            throw new IllegalArgumentException("Koordinat tidak valid");
        }
        this.lat = lat;
        this.lng = lng;
        this.updatedAt = new Date();
    }

    public double hitungJarak(Lokasi l) {
        double radius = 6371.0;
        double dLat = Math.toRadians(l.lat - lat);
        double dLng = Math.toRadians(l.lng - lng);
        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
                + Math.cos(Math.toRadians(lat)) * Math.cos(Math.toRadians(l.lat))
                * Math.sin(dLng / 2) * Math.sin(dLng / 2);
        return radius * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    }

    public double getLat() { return lat; }
    public double getLng() { return lng; }
    public Date getUpdatedAt() { return updatedAt; }
}
