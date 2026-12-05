package swash.pesanan;

import swash.config.SwashConfig;
import swash.driver.Lokasi;
import swash.driver.Tugas;
import swash.pembayaran.Pembayaran;
import swash.pembayaran.Tagihan;
import swash.profil.Alamat;

public class Order {
    private int id;
    private String code;
    private int customerId;
    private Integer driverId;
    private String service;
    private String deliveryType;
    private String addressType;
    private String address;
    private Double lat;
    private Double lng;
    private String pickupDate;
    private String pickupTime;
    private Double weight;
    private Double driverWeight;
    private String weighedAt;
    private String approvedAt;
    private Integer price;
    private String status;
    private String paymentMethod;
    private String paymentStatus;
    private String paymentProof;
    private String paymentSender;
    private String paymentNote;
    private String paymentRejectReason;
    private String paidAt;
    private String source;
    private String customerName;
    private String customerPhone;
    private String createdAt;
    private String updatedAt;

    private String joinedCustomerName;
    private String joinedCustomerPhone;
    private String joinedDriverName;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getCode() { return code != null ? code : String.format("SW-%05d", id); }
    public void setCode(String code) { this.code = code; }

    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public Integer getDriverId() { return driverId; }
    public void setDriverId(Integer driverId) { this.driverId = driverId; }

    public String getService() { return service; }
    public void setService(String service) { this.service = service; }

    public String getDeliveryType() { return deliveryType; }
    public void setDeliveryType(String deliveryType) { this.deliveryType = deliveryType; }

    public String getAddressType() { return addressType; }
    public void setAddressType(String addressType) { this.addressType = addressType; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public Double getLat() { return lat; }
    public void setLat(Double lat) { this.lat = lat; }

    public Double getLng() { return lng; }
    public void setLng(Double lng) { this.lng = lng; }

    public String getPickupDate() { return pickupDate; }
    public void setPickupDate(String pickupDate) { this.pickupDate = pickupDate; }

    public String getPickupTime() { return pickupTime; }
    public void setPickupTime(String pickupTime) { this.pickupTime = pickupTime; }

    public Double getWeight() { return weight; }
    public void setWeight(Double weight) { this.weight = weight; }

    public Double getDriverWeight() { return driverWeight; }
    public void setDriverWeight(Double driverWeight) { this.driverWeight = driverWeight; }

    public String getWeighedAt() { return weighedAt; }
    public void setWeighedAt(String weighedAt) { this.weighedAt = weighedAt; }

    public String getApprovedAt() { return approvedAt; }
    public void setApprovedAt(String approvedAt) { this.approvedAt = approvedAt; }

    public Integer getPrice() { return price; }
    public void setPrice(Integer price) { this.price = price; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    public String getPaymentStatus() { return paymentStatus; }
    public void setPaymentStatus(String paymentStatus) { this.paymentStatus = paymentStatus; }

    public String getPaymentProof() { return paymentProof; }
    public void setPaymentProof(String paymentProof) { this.paymentProof = paymentProof; }

    public String getPaymentSender() { return paymentSender; }
    public void setPaymentSender(String paymentSender) { this.paymentSender = paymentSender; }

    public String getPaymentNote() { return paymentNote; }
    public void setPaymentNote(String paymentNote) { this.paymentNote = paymentNote; }

    public String getPaymentRejectReason() { return paymentRejectReason; }
    public void setPaymentRejectReason(String paymentRejectReason) { this.paymentRejectReason = paymentRejectReason; }

    public String getPaidAt() { return paidAt; }
    public void setPaidAt(String paidAt) { this.paidAt = paidAt; }

    public String getSource() { return source != null ? source : "online"; }
    public void setSource(String source) { this.source = source; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public String getCreatedAt() { return createdAt; }
    public void setCreatedAt(String createdAt) { this.createdAt = createdAt; }

    public String getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(String updatedAt) { this.updatedAt = updatedAt; }

    public String getJoinedCustomerName() { return joinedCustomerName; }
    public void setJoinedCustomerName(String joinedCustomerName) { this.joinedCustomerName = joinedCustomerName; }

    public String getJoinedCustomerPhone() { return joinedCustomerPhone; }
    public void setJoinedCustomerPhone(String joinedCustomerPhone) { this.joinedCustomerPhone = joinedCustomerPhone; }

    public String getJoinedDriverName() { return joinedDriverName; }
    public void setJoinedDriverName(String joinedDriverName) { this.joinedDriverName = joinedDriverName; }

    public Layanan getLayananObj() { return Layanan.fromKode(service); }

    public StatusPesanan getStatusPesanan() { return StatusPesanan.fromKode(status); }

    public JadwalPickup getJadwalPickupObj() { return new JadwalPickup(pickupDate, pickupTime); }

    public Alamat getAlamatObj() { return new Alamat(address); }

    public Lokasi getLokasiObj() { return new Lokasi(lat, lng); }

    public Tagihan getTagihanObj() { return new Tagihan(this); }

    public Pembayaran getPembayaranObj() { return Pembayaran.fromMethod(paymentMethod); }

    public Tugas toTugas() { return Tugas.fromOrder(this); }

    public int hitungTotal(double beratKg) { return getLayananObj().hitungBiaya(beratKg); }

    public String getServiceName() { return getLayananObj().getNama(); }

    public String getStatusLabel() { return getStatusPesanan().getLabel(); }

    public String getDeliveryLabel() {
        return "antar_jemput".equals(deliveryType) ? "Antar jemput" : "Antar saja";
    }

    public String getPaymentMethodLabel() {
        if (paymentMethod == null || paymentMethod.isBlank()) return "-";
        return getPembayaranObj().getNamaMetode();
    }

    public String getCustomerLabel() {
        if (customerName != null && !customerName.isBlank()) return customerName;
        if (joinedCustomerName != null && !joinedCustomerName.isBlank()) return joinedCustomerName;
        return "-";
    }

    public String getEffectiveCustomerPhone() {
        if (customerPhone != null && !customerPhone.isBlank()) return customerPhone;
        if (joinedCustomerPhone != null && !joinedCustomerPhone.isBlank()) return joinedCustomerPhone;
        return "-";
    }

    public String getPaymentState() {
        if (paymentStatus != null && !paymentStatus.isBlank()) return paymentStatus;
        return paidAt != null ? "paid" : "waiting";
    }

    public String getPriceFormatted() {
        return price != null ? SwashConfig.formatRupiah(price) : "-";
    }

    public boolean isApproved() {
        return approvedAt != null && !approvedAt.isBlank();
    }

    public int getStatusStep() { return getStatusPesanan().getStep(); }

    public String getAdminKey() {
        if ("menunggu_pickup".equals(status) && driverId == null) return "waiting_acc";
        if ("menunggu_pickup".equals(status)) return "pickup";
        if ("menunggu_konfirmasi".equals(status)) return "verify";
        if ("menunggu_pembayaran".equals(status)) return "payment";
        if ("diproses".equals(status)) return "processing";
        if ("diantar".equals(status)) return "delivery";
        return "complete";
    }

    public String getStatusBadgeClass() { return getStatusPesanan().getBadgeClass(); }
}
