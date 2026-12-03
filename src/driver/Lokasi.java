/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package driver;

import java.util.Date;

/**
 *
 * @author LENOVO
 */
public class Lokasi {

    // Atribut
    private double lat;
    private double lng;
    private Date updatedAt;

    // Constructor
    public Lokasi(double lat, double lng) {
        update(lat, lng);
    }

    // Memperbarui lokasi
    public void update(double lat, double lng) {

        if (!Double.isFinite(lat) || lat < -90 || lat > 90) {
            throw new IllegalArgumentException(
                "Latitude tidak valid!"
            );
        }

        if (!Double.isFinite(lng) || lng < -180 || lng > 180) {
            throw new IllegalArgumentException(
                "Longitude tidak valid!"
            );
        }

        this.lat = lat;
        this.lng = lng;
        this.updatedAt = new Date();
    }

    // Menghitung jarak antara dua lokasi (km)
    public double hitungJarak(Lokasi l) {

        if (l == null) {
            throw new IllegalArgumentException(
                "Lokasi tujuan tidak boleh kosong!"
            );
        }

        double radiusBumi = 6371;

        double selisihLat = Math.toRadians(l.lat - this.lat);
        double selisihLng = Math.toRadians(l.lng - this.lng);

        double a = Math.sin(selisihLat / 2)
                * Math.sin(selisihLat / 2)
                + Math.cos(Math.toRadians(this.lat))
                * Math.cos(Math.toRadians(l.lat))
                * Math.sin(selisihLng / 2)
                * Math.sin(selisihLng / 2);

        a = Math.max(0, Math.min(1, a));

        double c = 2 * Math.atan2(
                Math.sqrt(a), Math.sqrt(1 - a)
        );

        return radiusBumi * c;
    }

    // Getter
    public double getLat() {
        return lat;
    }

    public double getLng() {
        return lng;
    }

    public Date getUpdatedAt() {
        return new Date(updatedAt.getTime());
    }
}
