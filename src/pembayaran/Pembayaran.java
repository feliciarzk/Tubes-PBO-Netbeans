/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package pembayaran;

/**
 *
 * @author LOQ
 */
package pembayaran;

public interface Pembayaran {
    boolean proses(Tagihan t);
    boolean validasi();
}