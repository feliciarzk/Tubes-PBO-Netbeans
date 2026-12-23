# SWASH (Smart Wash & Scheduling Hub)

Aplikasi web layanan laundry antar-jemput untuk Tugas Besar Pemrograman Berorientasi Objek. SWASH menangani pemesanan online maupun di toko, penjemputan, penimbangan, pembayaran, pengantaran, hingga laporan.

## Daftar Isi

- [Gambaran Aplikasi](#gambaran-aplikasi)
- [Fitur](#fitur)
- [Teknologi](#teknologi)
- [Struktur Project](#struktur-project)
- [Class Diagram](#class-diagram)
- [Penerapan OOP](#penerapan-oop)
- [Cara Menjalankan](#cara-menjalankan)
- [Akun Demo](#akun-demo)
- [Alur Pesanan](#alur-pesanan)
- [Screenshot](#screenshot)
- [Pengujian SonarQube](#pengujian-sonarqube)
- [Anggota Kelompok](#anggota-kelompok)

## Gambaran Aplikasi

SWASH (Smart Wash & Scheduling Hub) adalah aplikasi laundry berbasis web yang melayani pemesanan online maupun langsung di toko, dengan tiga peran pengguna: **Pelanggan** (membuat dan memantau pesanan), **Admin** (memverifikasi dan mengelola operasional), dan **Driver** (menjemput dan mengantar cucian). Kode awalnya berupa package Java biasa, lalu disambungkan ke frontend JSP dan Servlet dengan tampilan yang diselaraskan dengan project Pemrograman Web.

## Fitur

### Pelanggan
- Registrasi, login, ubah profil, ganti password, dan hapus akun
- Membuat pesanan antar-jemput atau antar saja: Cuci & Setrika (Rp8.000/kg), Cuci Kering (Rp6.000/kg), Setrika Saja (Rp5.000/kg)
- Melacak status pesanan dan estimasi tiba
- Memantau posisi driver di peta dan menghubungi lewat WhatsApp
- Membayar via Transfer Bank BCA atau QRIS, serta melihat riwayat pembayaran

### Admin
- Dashboard dengan grafik pendapatan dan diagram status pesanan
- Kelola pesanan online dan offline, termasuk verifikasi berat dan pembayaran
- Kelola layanan dan harga
- Jadwal pickup dan pengantaran
- Kelola driver: tambah driver, tugaskan driver, dan peta posisi
- Data pembayaran
- Manajemen shift (buka dan tutup toko) beserta laporan harian
- Laporan mingguan, bulanan, dan tahunan dengan unduh Excel

### Driver
- Melihat daftar tugas jemput dan antar
- Input berat cucian
- Melihat lokasi tugas dan rute pada peta
- Mengatur status online dan berbagi lokasi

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

Rancangan class dibuat dengan draw.io.

### Class Diagram Gabungan

![Class Diagram Gabungan](docs/class-gabungan.png)

Warna kotak menandai pembagian fitur tiap anggota.

<details>
<summary><b>Class diagram per fitur</b> (klik untuk membuka)</summary>

#### Manajemen Akun & Profil

![Manajemen Akun & Profil](docs/class-profil.png)

`User` adalah abstract class yang diwarisi `Customer`, `Admin`, dan `Driver`. `Customer` memiliki `Alamat` (komposisi).

#### Pesanan

![Pesanan](docs/class-pesanan.png)

`Pesanan` memakai `Layanan`, dijadwalkan lewat `JadwalPickup`, dan berstatus `StatusPesanan`.

#### Pembayaran

![Pembayaran](docs/class-pembayaran.png)

`Qris` dan `TransferBank` mengimplementasikan interface `Pembayaran`; `Tagihan` dibayar lewat interface tersebut.

#### Tugas Driver

![Tugas Driver](docs/class-driver.png)

`TugasJemput` dan `TugasAntar` mewarisi abstract class `Tugas`.

#### Pengelolaan Admin

![Pengelolaan Admin](docs/class-admin.png)

`LaporanPendapatan` dan `LaporanPesanan` mewarisi abstract class `Laporan`.

</details>

## Penerapan OOP

| Konsep | Penerapan |
|---|---|
| Abstraction | `User`, `Tugas`, dan `Laporan` sebagai abstract class |
| Inheritance | `Customer`, `Admin`, `Driver` mewarisi `User`; `TugasJemput`, `TugasAntar` mewarisi `Tugas`; `LaporanPendapatan`, `LaporanPesanan` mewarisi `Laporan` |
| Interface | `Pembayaran` diimplementasikan oleh `Qris` dan `TransferBank` |
| Polymorphism | Objek turunan diperlakukan sebagai tipe induknya, misalnya daftar tugas driver berisi `TugasJemput` dan `TugasAntar` |
| Composition | `Customer` memiliki `Alamat` |
| Aggregation | `Laporan` merangkum `Pesanan` |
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

1. Pelanggan membuat pesanan.
2. Admin menugaskan driver.
3. Driver menjemput, menimbang, dan memasukkan berat.
4. Admin memverifikasi berat dan harga, lalu tagihan diteruskan ke pelanggan.
5. Pelanggan membayar, lalu admin memverifikasi pembayaran.
6. Cucian diproses, diantar, dan selesai setelah diterima.

Pada jasa **antar saja**, cucian diserahkan langsung ke toko dan hanya diantar setelah selesai. Pesanan pelanggan yang datang ke toko diinput admin sebagai **pesanan offline** agar masuk laporan.

## Screenshot

Seluruh tampilan memakai data dummy.

### Halaman Login

![Halaman Login](docs/login.png)

Form email dan password. Setelah berhasil masuk, pengguna diarahkan ke dashboard sesuai perannya.

### Dashboard Pelanggan

![Dashboard Pelanggan](docs/pelanggan.png)

Kartu ringkasan (pesanan aktif, jadwal terdekat, jumlah yang perlu dibayar, total pesanan), pelacakan tahapan beserta estimasi tiba, detail pesanan, dan tabel pesanan berjalan.

### Dashboard Admin

![Dashboard Admin](docs/admin.png)

Total pesanan, pesanan yang perlu tindakan, berjalan, dan selesai, tabel Perlu Tindakan, jadwal driver, serta pendapatan.

### Beranda Driver

<img src="docs/driver.png" alt="Beranda Driver" width="320">

Saklar status Online untuk berbagi lokasi, ringkasan tugas, dan tugas berikutnya.

<details>
<summary><b>Tampilan lainnya: Pelanggan</b> (klik untuk membuka)</summary>

#### Halaman Register

![Halaman Register](docs/register.png)

Pembuatan akun baru dengan nama, email, password, dan konfirmasi password.

#### Buat Pesanan

![Buat Pesanan](docs/buat-pesanan.png)

Pilih layanan, jenis jasa (antar-jemput atau antar saja), tanggal dan jam pickup, serta alamat dari profil atau alamat lain.

#### Pesanan Saya

![Pesanan Saya](docs/pesanan-saya.png)

Daftar semua pesanan dengan berat, total, estimasi tiba, dan lencana status, termasuk penanda terlambat.

#### Antar Jemput

![Antar Jemput](docs/antar-jemput.png)

Progres penjemputan atau pengantaran, estimasi kedatangan, peta posisi driver, serta tombol chat dan telepon ke WhatsApp driver.

#### Pembayaran

![Pembayaran](docs/pembayaran.png)

Tagihan yang menunggu dibayar dengan pilihan metode, serta riwayat pembayaran.

#### Profil Pelanggan

![Profil Pelanggan](docs/profil-pelanggan.png)

Ubah nama dan nomor HP serta ganti password. Email dan kode pelanggan dikunci.

</details>

<details>
<summary><b>Tampilan lainnya: Admin</b> (klik untuk membuka)</summary>

#### Grafik dan Status Pesanan

![Grafik dan Status Pesanan](docs/admin-grafik.png)

Perbandingan pendapatan, pesanan terbaru, dan diagram donat status pesanan.

#### Kelola Pesanan

![Kelola Pesanan](docs/kelola-pesanan.png)

Semua pesanan online dan offline dengan filter, pencarian, tombol aksi sesuai status, tambah pesanan offline, ekspor CSV, dan cetak.

#### Jadwal Pickup

![Jadwal Pickup](docs/jadwal-pickup.png)

Jadwal penjemputan dan pengantaran beserta driver dan statusnya.

#### Kelola Driver

![Kelola Driver](docs/kelola-driver.png)

Ringkasan jumlah driver, tambah akun driver, daftar driver, dan peta posisi.

#### Penugasan Driver

![Penugasan Driver](docs/penugasan-driver.png)

Menugaskan driver ke pesanan dan melihat daftar pickup.

#### Data Pembayaran

![Data Pembayaran](docs/data-pembayaran.png)

Memantau transaksi lunas dan belum lunas beserta total pendapatan.

#### Manajemen Shift

![Manajemen Shift](docs/shift.png)

Buka dan tutup toko serta laporan harian.

#### Laporan (Ringkasan)

![Laporan (Ringkasan)](docs/laporan.png)

Laporan mingguan, bulanan, atau tahunan dengan tombol Unduh Excel.

#### Laporan (Rincian)

![Laporan (Rincian)](docs/laporan-rincian.png)

Rincian per layanan, status, jenis jasa, metode pembayaran, dan kinerja driver.

#### Profil Admin

![Profil Admin](docs/profil-admin.png)

Ubah nama dan nomor HP, ganti password, dan keluar.

</details>

<details>
<summary><b>Tampilan lainnya: Driver</b> (klik untuk membuka)</summary>

#### Peta Driver

<img src="docs/driver-peta.png" alt="Peta Driver" width="320">

Titik jemput, titik antar, outlet, dan posisi driver.

#### Profil Driver

<img src="docs/driver-profil.png" alt="Profil Driver" width="320">

Data driver dan kendaraan, hanya dapat dilihat karena dikelola admin.

#### Pengaturan Driver

<img src="docs/driver-pengaturan.png" alt="Pengaturan Driver" width="320">

Pengaturan berbagi lokasi dan tampilan peta.

</details>

## Pengujian SonarQube

Kualitas kode diuji dengan **SonarQube Cloud** (analisis otomatis) pada branch `master`, 23 Desember 2026, dengan 8,6k baris kode.

| Aspek | Sebelum perbaikan | Sesudah perbaikan |
|---|---|---|
| Quality Gate | Passed | **Passed** |
| Security | 0 issue (A) | **0 issue (A)** |
| Reliability | 6 issue (C) | **0 issue (A)** |
| Maintainability | 0 issue (A) | **0 issue (A)** |
| Duplications | 0,0% | **0,0%** |

Issue Reliability yang diperbaiki:
- Kolom isian di halaman admin Layanan dan Pesanan dihubungkan dengan label.
- Penanganan error ditambahkan pada fitur salin di halaman pembayaran.

Code coverage tidak diukur karena tidak tersedia pada analisis otomatis.

### Sesudah Perbaikan

![SonarQube sesudah perbaikan](docs/sonarqube-sesudah.png)

<details>
<summary><b>Hasil sebelum perbaikan</b> (klik untuk membuka)</summary>

#### Sebelum Perbaikan

![SonarQube sebelum perbaikan](docs/sonarqube-sebelum.png)

</details>

## Anggota Kelompok

| Nama | NIM | Modul |
|---|---|---|
| Felicia Rizka Putri | 103092400035 | Profil |
| Selvi Alfiana Dewi | 103092400032 | Pesanan |
| Shofie Choirunnisa Hafidh | 103092400016 | Pembayaran |
| M. Zainul Karohman | 103092400065 | Driver |
| Abi Darda | 103092400020 | Admin |

Dosen pengampu: Yohanes Setiawan, S.Si., M.Kom.
