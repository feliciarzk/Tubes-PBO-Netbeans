# SWASH (Smart Wash & Scheduling Hub)

Aplikasi web layanan laundry untuk Tugas Besar Pemrograman Berorientasi Objek. SWASH menangani pemesanan, penjemputan, penimbangan, pembayaran, pengantaran, hingga laporan.

## Daftar Isi

- [Fitur](#fitur)
- [Teknologi](#teknologi)
- [Struktur Project](#struktur-project)
- [Class Diagram](#class-diagram)
- [Penerapan OOP](#penerapan-oop)
- [Cara Menjalankan](#cara-menjalankan)
- [Akun Demo](#akun-demo)
- [Alur Pesanan](#alur-pesanan)
- [Screenshot](#screenshot)
- [Anggota Kelompok](#anggota-kelompok)

## Fitur

### Pelanggan
- Registrasi, login, kelola profil, dan hapus akun
- Membuat pesanan: Cuci Setrika (Rp8.000/kg), Cuci Kering (Rp6.000/kg), Setrika Saja (Rp5.000/kg)
- Melihat status pesanan dan peta antar jemput
- Pembayaran dan riwayat pembayaran

### Admin
- Dashboard dengan grafik dan diagram status pesanan
- Kelola pesanan online dan offline
- Kelola driver: tambah driver, tugaskan driver, daftar pickup, dan peta
- Manajemen shift toko
- Laporan mingguan, bulanan, dan tahunan

### Driver
- Melihat daftar tugas jemput dan antar
- Input berat cucian
- Melihat lokasi tugas pada peta

## Teknologi

| Bagian | Teknologi |
|---|---|
| Bahasa | Java (JDK 11 atau lebih baru) |
| Web | JSP dan Jakarta Servlet (pola MVC) |
| Server | Apache Tomcat 10 atau lebih baru |
| IDE | Apache NetBeans (project Ant) |
| Data | Data dummy melalui class repository |

## Struktur Project

```
Tubes-PBO/
├── src/ (Source Packages)
│   ├── admin/        Laporan, LaporanPendapatan, LaporanPesanan
│   ├── controller/   seluruh servlet
│   ├── driver/       Lokasi, Tugas, TugasAntar, TugasJemput
│   ├── pembayaran/   Pembayaran, Qris, Tagihan, TransferBank
│   ├── pesanan/      JadwalPickup, Layanan, Pesanan, StatusPesanan
│   ├── profil/       User, Customer, Admin, Driver, Alamat
│   ├── repository/   akses data
│   └── util/         fungsi bantu, termasuk ekspor Excel
├── web/
│   ├── WEB-INF/views/  JSP admin, customer, driver, partials
│   ├── css/  images/  js/
│   └── index.jsp
└── build.xml
```

## Class Diagram

Diagram ringkas hierarki class utama:

```mermaid
classDiagram
    class User { <<abstract>> }
    User <|-- Customer
    User <|-- Admin
    User <|-- Driver
    class Tugas { <<abstract>> }
    Tugas <|-- TugasJemput
    Tugas <|-- TugasAntar
    class Laporan { <<abstract>> }
    Laporan <|-- LaporanPendapatan
    Laporan <|-- LaporanPesanan
    class Pembayaran { <<interface>> }
    Pembayaran <|.. Qris
    Pembayaran <|.. TransferBank
    class StatusPesanan { <<enumeration>> }
    Pesanan --> StatusPesanan
```

## Penerapan OOP

| Konsep | Penerapan |
|---|---|
| Abstraction | `User`, `Tugas`, dan `Laporan` sebagai abstract class |
| Inheritance | `Customer`, `Admin`, `Driver` mewarisi `User`; `TugasJemput`, `TugasAntar` mewarisi `Tugas`; `LaporanPendapatan`, `LaporanPesanan` mewarisi `Laporan` |
| Interface | `Pembayaran` diimplementasikan oleh `Qris` dan `TransferBank` |
| Polymorphism | Objek turunan diperlakukan sebagai tipe induknya, misalnya daftar tugas driver berisi `TugasJemput` dan `TugasAntar` |
| Encapsulation | Data diakses lewat method, misalnya `getTagihan()` dan `getDaftarTugas()` |

## Cara Menjalankan

1. Clone repository:
   ```bash
   git clone https://github.com/feliciarzk/Tubes-PBO-Netbeans.git
   ```
2. Buka project di NetBeans lewat **File > Open Project**.
3. Tambahkan server Apache Tomcat di **Tools > Servers**.
4. Klik kanan project, pilih **Clean and Build**, lalu **Run**.
5. Buka `http://localhost:8080/Tubes-PBO`.

## Akun Demo

| Role | Email | Password |
|---|---|---|
| Pelanggan | pelanggan@swash.test | password |
| Admin | admin@swash.test | password |
| Driver | driver@swash.test | password |

## Alur Pesanan

```mermaid
flowchart LR
    A[Dipesan] --> B[Dijadwalkan] --> C[Penjemputan] --> D[Pembayaran] --> E[Diproses] --> F[Pengantaran] --> G[Selesai]
```

## Screenshot

### Login
![Login](docs/login.png)

### Dashboard Pelanggan
![Dashboard Pelanggan](docs/pelanggan.png)

### Dashboard Admin
![Dashboard Admin](docs/admin.png)

### Beranda Driver
<img src="docs/driver.png" alt="Beranda Driver" width="320">

## Anggota Kelompok

| Nama | NIM | Modul |
|---|---|---|
| Felicia Rizka Putri | 103092400035 | Profil |
| Selvi Alfiana Dewi | 103092400032 | Pesanan |
| Shofie Choirunnisa Hafidh | 103092400016 | Pembayaran |
| M. Zainul Karohman | 103092400065 | Driver |
| Abi Darda | 103092400020 | Admin |

Dosen pengampu: Yohanes Setiawan, S.Si., M.Kom.
