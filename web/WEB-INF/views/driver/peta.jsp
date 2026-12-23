<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<% String pageTitle = "Peta"; String menuAktif = "peta"; %>
<%@ include file="/WEB-INF/views/partials/driver_header.jspf" %>
<%
    List<Tugas> daftar = (List<Tugas>) request.getAttribute("tugasList");
    StringBuilder json = new StringBuilder("[");
    int no = 0;
    for (Tugas t : daftar) {
        if ("selesai".equals(t.getStatus())) continue;
        Pesanan p = t.getPesanan();
        String alamat = p.getAlamatPickup().getAlamatLengkap();
        driver.Lokasi titikAlamat = Ui.lokasiAlamat(alamat);
        double lat = titikAlamat.getLat();
        double lng = titikAlamat.getLng();
        if (no > 0) json.append(",");
        no++;
        json.append("{\"n\":").append(no)
            .append(",\"jenis\":\"").append(t.getJenis().toLowerCase())
            .append("\",\"info\":\"").append(H.e(t.getJenis() + " · " + p.getCustomer().getNama() + " · " + p.getKode()).replace("\\", "\\\\"))
            .append("\",\"alamat\":\"").append(H.e(alamat).replace("\\", "\\\\"))
            .append("\",\"lat\":").append(String.format(java.util.Locale.US, "%.5f", lat))
            .append(",\"lng\":").append(String.format(java.util.Locale.US, "%.5f", lng)).append("}");
    }
    json.append("]");
%>
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" integrity="sha384-sHL9NAb7lN7rfvG5lfHpm643Xkcjzp4jFvuavGOndn6pjVqS6ny56CAt3nsEVT4H" crossorigin="anonymous">
<div class="map-head"><h1 class="page-title">Peta</h1><span data-track-status data-state="searching">Mencari lokasi...</span></div>
<div class="map-wrap">
    <div id="map" class="map-box is-tall"></div>
    <button type="button" class="map-fab" id="locate" aria-label="Pusatkan ke posisiku"><i class="bi bi-crosshair"></i></button>
</div>
<div class="map-legend"><span><i class="lg-jemput"></i>Jemput</span><span><i class="lg-antar"></i>Antar</span><span><i class="lg-outlet"></i>Outlet</span><span><i class="lg-me"></i>Posisimu</span></div>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" integrity="sha384-cxOPjt7s7Iz04uaHJceBmS+qpjv2JkIHNVcuOrM+YHwZOmJGBXI00mdUXEq65HTH" crossorigin="anonymous"></script>
<script>
window.addEventListener('load', function () {
    var tugas = <%= json %>;
    var pusat = [-7.2575, 112.7521];
    var peta = L.map('map').setView(pusat, 12);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', { maxZoom: 19, attribution: '&copy; OpenStreetMap' }).addTo(peta);

    function pin(kelas, teks) {
        return L.divIcon({ className: '', html: '<div class="sw-pin sw-pin-' + kelas + '">' + teks + '</div>', iconSize: [30, 30], iconAnchor: [15, 15] });
    }

    L.marker(pusat, { icon: pin('outlet', 'O') }).addTo(peta).bindPopup('SWASH Laundry (outlet)');

    var titik = [pusat];
    if (SwashDriver.settings().markers) {
        tugas.forEach(function (t) {
            L.marker([t.lat, t.lng], { icon: pin(t.jenis, t.n) }).addTo(peta).bindPopup('<strong>' + t.info + '</strong><br>' + t.alamat);
            titik.push([t.lat, t.lng]);
        });
    }
    if (titik.length > 1) { peta.fitBounds(titik, { padding: [40, 40] }); }

    var saya = null;
    SwashDriver.onPosition(function (lat, lng) {
        if (!saya) {
            saya = L.circleMarker([lat, lng], { radius: 9, color: '#fff', weight: 3, fillColor: '#2563eb', fillOpacity: 1 }).addTo(peta);
        } else {
            saya.setLatLng([lat, lng]);
        }
        if (SwashDriver.settings().follow) { peta.setView([lat, lng], Math.max(peta.getZoom(), 14)); }
    });

    document.getElementById('locate').addEventListener('click', function () {
        var p = SwashDriver.position();
        if (p) { peta.setView([p.lat, p.lng], 15); return; }
        if (navigator.geolocation) {
            navigator.geolocation.getCurrentPosition(function (x) { peta.setView([x.coords.latitude, x.coords.longitude], 15); });
        }
    });
});
</script>
<%@ include file="/WEB-INF/views/partials/driver_footer.jspf" %>
