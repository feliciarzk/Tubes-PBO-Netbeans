/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pesanan;

import java.util.Date;
/**
 *
 * @author Selvi Alfiana
 */
public class JadwalPickup {

    private Date tanggal;
    private String slot;

    public JadwalPickup(Date tanggal, String slot) {
        if (tanggal == null || tanggal.before(new Date())) {
            throw new IllegalArgumentException(
                "Tanggal pickup tidak valid!"
            );
        }

        if (slot == null || slot.trim().isEmpty()) {
            throw new IllegalArgumentException(
                "Slot pickup harus diisi!"
            );
        }

        this.tanggal = new Date(tanggal.getTime());
        this.slot = slot.trim();
    }

    public boolean isTersedia() {
        return tanggal != null
            && slot != null
            && !slot.trim().isEmpty()
            && !tanggal.before(new Date());
    }

    public void ubahJadwal(Date tanggal, String slot) {

        if (tanggal == null || tanggal.before(new Date())) {
            throw new IllegalArgumentException(
                "Tanggal pickup tidak valid!"
            );
        }

        if (slot == null || slot.trim().isEmpty()) {
            throw new IllegalArgumentException(
                "Slot pickup harus diisi!"
            );
        }

        this.tanggal = new Date(tanggal.getTime());
        this.slot = slot.trim();
    }

    public Date getTanggal() {
        return new Date(tanggal.getTime());
    }

    public String getSlot() {
        return slot;
    }
}
