# Dokumentasi Educational Ticketing API

Dokumentasi ini dibuat berdasarkan file spesifikasi OpenAPI [openapi.yaml](file:///c:/semester 6/TBMobile/tb_kel6/openapi.yaml) yang digunakan sebagai alat bantu ajar bagi siswa aplikasi mobile.

API ini menggunakan arsitektur REST. Autentikasi menggunakan token JWT Bearer yang diberikan saat pendaftaran/masuk (register/login) dan dicabut saat keluar (logout).

---

## 📌 Informasi Umum
* **Judul API**: Educational Ticketing API
* **Versi**: 1.0.0
* **Base URL**: `http://localhost:8080` (Pengembangan Lokal)
* **Metode Keamanan**: HTTP Bearer Auth (JWT Token)

---

## 🔑 Keamanan (Security)

Untuk endpoint yang ditandai memerlukan gembok/autentikasi, Anda harus menyertakan header HTTP berikut:
```http
Authorization: Bearer <your_jwt_token>
```

---

## 🗺️ Ringkasan Endpoint

| No | Kategori | Endpoint | HTTP Method | Autentikasi | Deskripsi |
|---|---|---|---|---|---|
| 1 | **Health** | `/health` | `GET` | ❌ Tidak | Cek kesehatan sistem |
| 2 | **Auth** | `/api/v1/auth/register` | `POST` | ❌ Tidak | Pendaftaran pengguna baru |
| 3 | **Auth** | `/api/v1/auth/login` | `POST` | ❌ Tidak | Masuk ke sistem (Login) |
| 4 | **Auth** | `/api/v1/auth/logout` | `POST` |  Mulai sesi baru (Revoke JWT) |
| 5 | **Profile** | `/api/v1/me` | `GET` |  Dapatkan profil saat ini |
| 6 | **Profile** | `/api/v1/me` | `PATCH` |  Perbarui profil pengguna |
| 7 | **Catalogue** | `/api/v1/categories` | `GET` | ❌ Tidak | Daftar kategori acara/event |
| 8 | **Catalogue** | `/api/v1/events` | `GET` | ❌ Tidak | Daftar acara yang diterbitkan |
| 9 | **Catalogue** | `/api/v1/events/{id}` | `GET` | ❌ Tidak | Rincian detail acara |
| 10 | **Orders** | `/api/v1/orders` | `POST` |  Buat pesanan tiket baru |
| 11 | **Orders** | `/api/v1/orders` | `GET` |  Daftar pesanan pengguna saat ini |
| 12 | **Orders** | `/api/v1/orders/{id}` | `GET` |  Detail pesanan (hanya pemilik) |
| 13 | **Orders** | `/api/v1/orders/{id}/cancel` | `POST` |  Batalkan pesanan tertunda |
| 14 | **Payments** | `/api/v1/orders/{id}/pay` | `POST` |  Simulasi pembayaran pesanan |
| 15 | **Tickets** | `/api/v1/tickets` | `GET` |  Daftar tiket milik pengguna |
| 16 | **Tickets** | `/api/v1/tickets/{id}` | `GET` |  Detail tiket (hanya pemilik) |

---

## 📂 Rincian Endpoint

### 🩺 Health (Kesehatan Sistem)

#### `GET /health`
* **Deskripsi**: Melakukan pemeriksaan status kesehatan server.
* **Respons**:
  * **200 OK**: Sistem berjalan dengan baik.
    ```json
    {
      "data": {
        "status": "ok"
      },
      "message": "success"
    }
    ```

---

### 🔐 Auth (Autentikasi)

#### `POST /api/v1/auth/register`
* **Deskripsi**: Melakukan registrasi pengguna baru.
* **Body Permintaan (JSON)**:
  * `name` (string, wajib, min: 2, max: 100): Nama lengkap pengguna. Contoh: `"Haris Oche"`
  * `email` (string, wajib, format: email): Alamat email unik. Contoh: `"haris@example.com"`
  * `password` (string, wajib, min: 8, max: 72): Password pengguna. Contoh: `"password123"`
* **Respons**:
  * **201 Created**: Pendaftaran berhasil, mengembalikan token akses JWT.
    * Tipe respons: `#components/schemas/AuthEnvelope`
  * **409 Conflict**: Email sudah terdaftar.
  * **422 Unprocessable Entity**: Validasi gagal (misal email tidak valid, password kurang panjang).

#### `POST /api/v1/auth/login`
* **Deskripsi**: Masuk ke sistem menggunakan email dan password untuk mendapatkan token JWT.
* **Body Permintaan (JSON)**:
  * `email` (string, wajib, format: email)
  * `password` (string, wajib)
* **Respons**:
  * **200 OK**: Login sukses, mengembalikan token akses JWT.
    * Tipe respons: `#components/schemas/AuthEnvelope`
  * **401 Unauthorized**: Email atau password salah.
  * **422 Unprocessable Entity**: Data input tidak valid.

#### `POST /api/v1/auth/logout`
* **Deskripsi**: Menghentikan sesi aktif dan mencabut token JWT yang digunakan saat ini.
* **Keamanan**: Memerlukan Token Bearer
* **Respons**:
  * **200 OK**: Logout sukses.
    ```json
    {
      "data": null,
      "message": "logged out successfully"
    }
    ```
  * **401 Unauthorized**: Token tidak valid atau tidak disediakan.

---

### 👤 Profile (Profil Pengguna)

#### `GET /api/v1/me`
* **Deskripsi**: Mendapatkan informasi profil dari pengguna yang sedang masuk.
* **Keamanan**: Memerlukan Token Bearer
* **Respons**:
  * **200 OK**: Mengembalikan data profil pengguna.
    * Tipe respons: `#components/schemas/UserEnvelope`
  * **401 Unauthorized**: Tidak memiliki otorisasi.

#### `PATCH /api/v1/me`
* **Deskripsi**: Memperbarui nama pada profil pengguna saat ini.
* **Keamanan**: Memerlukan Token Bearer
* **Body Permintaan (JSON)**:
  * `name` (string, wajib, min: 2, max: 100): Nama baru pengguna.
* **Respons**:
  * **200 OK**: Profil berhasil diperbarui.
    * Tipe respons: `#components/schemas/UserEnvelope`
  * **401 Unauthorized**: Tidak memiliki otorisasi.
  * **422 Unprocessable Entity**: Validasi gagal.

---

### 📅 Catalogue (Katalog Acara)

#### `GET /api/v1/categories`
* **Deskripsi**: Mendapatkan semua daftar kategori acara/event yang tersedia.
* **Respons**:
  * **200 OK**: Mengembalikan daftar kategori.
    * Tipe respons: `#components/schemas/CategoryListEnvelope`

#### `GET /api/v1/events`
* **Deskripsi**: Mendapatkan daftar acara (event) yang sudah diterbitkan. Mendukung pencarian, filter, dan paginasi.
* **Parameter Query**:
  * `page` (integer, opsional, default: 1, min: 1): Halaman data ke-n.
  * `per_page` (integer, opsional, default: 10, min: 1, max: 50): Jumlah data per halaman.
  * `search` (string, opsional): Kata kunci pencarian judul acara.
  * `category_id` (integer, format: int64, opsional): Filter berdasarkan ID kategori.
  * `city` (string, opsional): Filter berdasarkan kota tempat acara diadakan.
  * `sort` (string, opsional): Urutan hasil. Pilihan: `event_at_asc`, `event_at_desc`, `price_asc`, `price_desc`.
* **Respons**:
  * **200 OK**: Mengembalikan daftar ringkasan acara beserta metadata paginasi.
    * Tipe respons: `#components/schemas/EventListEnvelope`

#### `GET /api/v1/events/{id}`
* **Deskripsi**: Mendapatkan informasi rinci mengenai satu acara tertentu berdasarkan ID (hanya acara yang berstatus *published*).
* **Parameter Path**:
  * `id` (integer, format: int64, wajib): ID unik acara.
* **Respons**:
  * **200 OK**: Mengembalikan detail acara lengkap beserta daftar tipe tiket.
    * Tipe respons: `#components/schemas/EventDetailEnvelope`
  * **404 Not Found**: Acara tidak ditemukan atau belum diterbitkan.

---

### 🛒 Orders (Pemesanan)

#### `POST /api/v1/orders`
* **Deskripsi**: Membuat pemesanan tiket baru. Pembatasan: Hanya diperbolehkan memesan **satu tipe tiket per satu pesanan**.
* **Keamanan**: Memerlukan Token Bearer
* **Body Permintaan (JSON)**:
  * `ticket_type_id` (integer, format: int64, wajib): ID tipe tiket yang dipesan.
  * `quantity` (integer, wajib, min: 1, max: 10): Jumlah tiket yang ingin dibeli.
* **Respons**:
  * **201 Created**: Pesanan berhasil dibuat dengan status awal `pending`.
    * Tipe respons: `#components/schemas/OrderEnvelope`
  * **400 Bad Request**: Permintaan tidak valid (misal, melebihi batas atau kuota habis).
  * **401 Unauthorized**: Tidak memiliki otorisasi.
  * **404 Not Found**: Tipe tiket atau acara tidak ditemukan.
  * **409 Conflict**: Terjadi konflik pada data (misal kehabisan stok seketika).
  * **422 Unprocessable Entity**: Validasi gagal.

#### `GET /api/v1/orders`
* **Deskripsi**: Mendapatkan semua daftar riwayat pesanan milik pengguna yang sedang login.
* **Keamanan**: Memerlukan Token Bearer
* **Parameter Query**:
  * `page` (integer, opsional, default: 1)
  * `per_page` (integer, opsional, default: 10)
* **Respons**:
  * **200 OK**: Daftar pesanan ditemukan.
    * Tipe respons: `#components/schemas/OrderListEnvelope`
  * **401 Unauthorized**: Tidak memiliki otorisasi.

#### `GET /api/v1/orders/{id}`
* **Deskripsi**: Mendapatkan detail satu pesanan spesifik. Hanya bisa diakses oleh pengguna pemilik pesanan tersebut.
* **Keamanan**: Memerlukan Token Bearer
* **Parameter Path**:
  * `id` (integer, format: int64, wajib): ID pesanan.
* **Respons**:
  * **200 OK**: Mengembalikan rincian pesanan.
    * Tipe respons: `#components/schemas/OrderEnvelope`
  * **401 Unauthorized**: Tidak memiliki otorisasi.
  * **404 Not Found**: Pesanan tidak ditemukan atau bukan milik pengguna tersebut.

#### `POST /api/v1/orders/{id}/cancel`
* **Deskripsi**: Membatalkan pesanan yang masih berstatus `pending`. Aksi ini akan mengembalikan stok tiket yang telah dipesan.
* **Keamanan**: Memerlukan Token Bearer
* **Parameter Path**:
  * `id` (integer, format: int64, wajib): ID pesanan yang ingin dibatalkan.
* **Respons**:
  * **200 OK**: Pesanan berhasil dibatalkan. Status berubah menjadi `cancelled`.
    * Tipe respons: `#components/schemas/OrderEnvelope`
  * **400 Bad Request**: Pesanan tidak dapat dibatalkan (misal karena sudah dibayar atau kedaluwarsa).
  * **401 Unauthorized**: Tidak memiliki otorisasi.
  * **404 Not Found**: Pesanan tidak ditemukan.

---

### 💳 Payments (Pembayaran)

#### `POST /api/v1/orders/{id}/pay`
* **Deskripsi**: Mensimulasikan pembayaran untuk pesanan yang berstatus `pending`. Jika sukses, sistem akan menghasilkan e-tiket secara otomatis.
* **Keamanan**: Memerlukan Token Bearer
* **Parameter Path**:
  * `id` (integer, format: int64, wajib): ID pesanan yang ingin dibayar.
* **Body Permintaan (JSON)**:
  * `payment_method` (string, wajib): Metode pembayaran yang dipilih. Pilihan: `bank_transfer`, `e_wallet`, `virtual_account`
* **Respons**:
  * **200 OK**: Pembayaran disimulasikan berhasil, status pesanan berubah menjadi `paid`, tiket berhasil dibuat.
    * Tipe respons: `#components/schemas/PayOrderEnvelope`
  * **400 Bad Request**: Gagal memproses pembayaran (misal pesanan sudah kedaluwarsa atau dibayar).
  * **401 Unauthorized**: Tidak memiliki otorisasi.
  * **404 Not Found**: Pesanan tidak ditemukan.
  * **422 Unprocessable Entity**: Metode pembayaran tidak valid.

---

### 🎫 Tickets (Tiket Digital)

#### `GET /api/v1/tickets`
* **Deskripsi**: Mendapatkan daftar e-tiket aktif maupun riwayat tiket milik pengguna yang sedang login.
* **Keamanan**: Memerlukan Token Bearer
* **Respons**:
  * **200 OK**: Mengembalikan daftar tiket.
    * Tipe respons: `#components/schemas/TicketListEnvelope`
  * **401 Unauthorized**: Tidak memiliki otorisasi.

#### `GET /api/v1/tickets/{id}`
* **Deskripsi**: Mendapatkan rincian detail dari satu e-tiket tertentu (termasuk nilai QR Code untuk verifikasi masuk). Hanya bisa diakses oleh pemilik tiket.
* **Keamanan**: Memerlukan Token Bearer
* **Parameter Path**:
  * `id` (integer, format: int64, wajib): ID tiket.
* **Respons**:
  * **200 OK**: Rincian detail e-tiket berhasil didapatkan.
    * Tipe respons: `#components/schemas/TicketDetailEnvelope`
  * **401 Unauthorized**: Tidak memiliki otorisasi.
  * **404 Not Found**: Tiket tidak ditemukan atau bukan milik pengguna tersebut.

---

## 🗃️ Skema Model Data (Schemas)

Berikut penjelasan model objek JSON yang dikirimkan atau dikembalikan oleh API:

#### 1. `HealthResponse`
* Status server.
* Properti:
  * `data` (object): Objek yang memuat `status` (string, contoh: `"ok"`).
  * `message` (string, contoh: `"success"`).

#### 2. `ErrorEnvelope`
* Wadah respons standar saat terjadi error (status 400, 401, 404, 409).
* Properti:
  * `message` (string): Detail pesan error (contoh: `"resource not found"`).

#### 3. `ValidationErrorEnvelope`
* Wadah respons saat terjadi kesalahan validasi input (status 422).
* Properti:
  * `message` (string, contoh: `"validation failed"`).
  * `errors` (object): Berisi key field bermasalah dan array pesan error-nya (contoh: `{"email": ["must be a valid email address"]}`).

#### 4. `NullEnvelope`
* Respons pembungkus standar yang mengembalikan data kosong (`null`).
* Properti:
  * `data` (null, nullable: true)
  * `message` (string)

#### 5. `PaginationMeta`
* Metadata paginasi untuk endpoint list.
* Properti:
  * `page` (integer): Halaman aktif saat ini.
  * `per_page` (integer): Jumlah item per halaman.
  * `total` (integer, format: int64): Total keseluruhan baris data.
  * `total_pages` (integer): Total halaman yang tersedia.

#### 6. `User`
* Data informasi pengguna.
* Properti:
  * `id` (integer, format: int64): ID unik pengguna.
  * `name` (string): Nama pengguna.
  * `email` (string, format: email): Email pengguna.
  * `created_at` (string, format: date-time): Tanggal dibuat.
  * `updated_at` (string, format: date-time): Tanggal diperbarui.

#### 7. `UserEnvelope`
* Pembungkus objek `User`.
* Properti:
  * `data` (`User`)
  * `message` (string)

#### 8. `AuthResult`
* Hasil setelah autentikasi berhasil (login/register).
* Properti:
  * `access_token` (string): Token JWT yang digunakan untuk melakukan request terautentikasi.
  * `token_type` (string, contoh: `"Bearer"`).
  * `expires_in` (integer, contoh: `86400` detik atau 24 jam).
  * `user` (`User`): Data diri pengguna.

#### 9. `AuthEnvelope`
* Pembungkus objek `AuthResult`.
* Properti:
  * `data` (`AuthResult`)
  * `message` (string)

#### 10. `CategoryDetail`
* Informasi lengkap mengenai kategori acara.
* Properti:
  * `id` (integer, format: int64)
  * `name` (string): Nama kategori (contoh: "Music Concert").
  * `slug` (string): Slug URL ramah SEO.
  * `created_at` (string, format: date-time)
  * `updated_at` (string, format: date-time)

#### 11. `CategoryListEnvelope`
* Pembungkus daftar array `CategoryDetail`.
* Properti:
  * `data` (array of `CategoryDetail`)
  * `message` (string)

#### 12. `CategoryRef`
* Referensi kategori singkat untuk ditampilkan pada detail acara.
* Properti:
  * `id` (integer, format: int64)
  * `name` (string)

#### 13. `VenueListRef`
* Referensi ringkas lokasi acara pada daftar katalog.
* Properti:
  * `id` (integer, format: int64)
  * `name` (string): Nama tempat (gedung/stadion).
  * `city` (string): Nama kota tempat lokasi tersebut.

#### 14. `VenueDetail`
* Informasi detail lokasi acara.
* Properti:
  * `id` (integer, format: int64)
  * `name` (string): Nama tempat.
  * `address` (string): Alamat lengkap tempat acara.
  * `city` (string): Nama kota.

#### 15. `EventListItem`
* Item acara ringkas yang muncul pada daftar katalog.
* Properti:
  * `id` (integer, format: int64)
  * `title` (string): Judul acara.
  * `slug` (string)
  * `poster_url` (string, nullable: true): URL tautan gambar poster.
  * `category` (`CategoryRef`)
  * `venue` (`VenueListRef`)
  * `event_at` (string, format: date-time): Waktu pelaksanaan acara.
  * `min_price` (number, format: double, nullable: true): Harga tiket terendah dari seluruh tiket tipe yang tersedia.
  * `is_available` (boolean): Apakah tiket masih tersedia untuk dipesan.

#### 16. `EventListEnvelope`
* Pembungkus array `EventListItem` dengan meta paginasi.
* Properti:
  * `data` (array of `EventListItem`)
  * `meta` (`PaginationMeta`)
  * `message` (string)

#### 17. `TicketTypeDetail`
* Rincian tipe tiket yang dijual di sebuah acara.
* Properti:
  * `id` (integer, format: int64)
  * `name` (string): Nama jenis tiket (contoh: "VIP", "Regular").
  * `price` (number, format: double): Harga per tiket.
  * `quota` (integer): Kuota awal tiket.
  * `sold_quantity` (integer): Jumlah tiket yang telah terjual.
  * `remaining_quantity` (integer): Sisa tiket yang tersedia.

#### 18. `EventDetail`
* Rincian lengkap acara.
* Properti:
  * `id` (integer, format: int64)
  * `title` (string)
  * `slug` (string)
  * `description` (string): Deskripsi lengkap acara.
  * `poster_url` (string, nullable: true)
  * `category` (`CategoryRef`)
  * `venue` (`VenueDetail`)
  * `event_at` (string, format: date-time)
  * `sales_start_at` (string, format: date-time): Tanggal dimulainya penjualan tiket.
  * `sales_end_at` (string, format: date-time): Tanggal penutupan penjualan tiket.
  * `status` (string): Status kelayakan acara (`draft`, `published`, `cancelled`, `completed`).
  * `ticket_types` (array of `TicketTypeDetail`): Daftar jenis tiket yang ditawarkan.

#### 19. `EventDetailEnvelope`
* Pembungkus objek `EventDetail`.
* Properti:
  * `data` (`EventDetail`)
  * `message` (string)

#### 20. `OrderItem`
* Rincian item tiket yang berada di dalam pemesanan.
* Properti:
  * `id` (integer, format: int64)
  * `ticket_type_id` (integer, format: int64)
  * `ticket_type_name` (string)
  * `event_title` (string)
  * `quantity` (integer): Jumlah tiket dipesan.
  * `price_per_ticket` (number, format: double): Harga per tiket saat dipesan.
  * `subtotal` (number, format: double): Hasil kali `quantity` * `price_per_ticket`.

#### 21. `Order`
* Informasi transaksi pemesanan.
* Properti:
  * `id` (integer, format: int64)
  * `order_code` (string, contoh: `"ORD-20260616-000001"`): Kode unik pemesanan.
  * `status` (string): Status pesanan (`pending`, `paid`, `cancelled`, `expired`).
  * `total_amount` (number, format: double): Jumlah total pembayaran.
  * `expired_at` (string, format: date-time): Batas akhir waktu pembayaran sebelum kedaluwarsa.
  * `paid_at` (string, format: date-time, nullable: true): Waktu pembayaran sukses dilakukan.
  * `cancelled_at` (string, format: date-time, nullable: true): Waktu pemesanan dibatalkan.
  * `created_at` (string, format: date-time): Waktu pembuatan pesanan.
  * `items` (array of `OrderItem`): Daftar item dalam pesanan.

#### 22. `OrderEnvelope`
* Pembungkus objek `Order`.
* Properti:
  * `data` (`Order`)
  * `message` (string)

#### 23. `OrderListEnvelope`
* Pembungkus array `Order` beserta metadata paginasi.
* Properti:
  * `data` (array of `Order`)
  * `meta` (`PaginationMeta`)
  * `message` (string)

#### 24. `PayOrderResult`
* Hasil setelah melakukan simulasi transaksi pembayaran.
* Properti:
  * `order_id` (integer, format: int64)
  * `order_code` (string)
  * `payment_status` (string): Status pembayaran (`success`, `failed`).
  * `order_status` (string): Status pesanan (`pending`, `paid`, `cancelled`, `expired`).
  * `payment_method` (string): Metode pembayaran yang digunakan.
  * `payment_code` (string, contoh: `"PAY-20260616-000001"`): Kode referensi pembayaran.
  * `amount` (number, format: double): Jumlah nominal yang dibayar.
  * `paid_at` (string, format: date-time): Waktu pelunasan.
  * `generated_ticket_count` (integer): Jumlah tiket fisik/digital yang diterbitkan.

#### 25. `PayOrderEnvelope`
* Pembungkus objek `PayOrderResult`.
* Properti:
  * `data` (`PayOrderResult`)
  * `message` (string)

#### 26. `TicketEventSummary`
* Informasi ringkas acara yang terikat pada daftar tiket pengguna.
* Properti:
  * `id` (integer, format: int64)
  * `title` (string)
  * `venue_name` (string)
  * `city` (string)
  * `event_at` (string, format: date-time)

#### 27. `TicketListItem`
* Model tiket dalam format daftar singkat.
* Properti:
  * `id` (integer, format: int64)
  * `ticket_code` (string, contoh: `"TIX-20260616-000001"`): Kode unik tiket.
  * `status` (string): Status tiket (`active`, `used`, `cancelled`).
  * `event` (`TicketEventSummary`)

#### 28. `TicketListEnvelope`
* Pembungkus array `TicketListItem`.
* Properti:
  * `data` (array of `TicketListItem`)
  * `message` (string)

#### 29. `TicketHolder`
* Informasi pemegang e-tiket (terkait data profil pembeli saat itu).
* Properti:
  * `name` (string)
  * `email` (string, format: email)

#### 30. `TicketEventDetail`
* Informasi detail lokasi dan tanggal acara untuk tiket digital.
* Properti:
  * `id` (integer, format: int64)
  * `title` (string)
  * `venue_name` (string)
  * `venue_address` (string)
  * `city` (string)
  * `event_at` (string, format: date-time)

#### 31. `TicketTypeMini`
* Informasi tipe tiket secara singkat untuk e-tiket.
* Properti:
  * `id` (integer, format: int64)
  * `name` (string)
  * `price` (number, format: double)

#### 32. `TicketDetail`
* Informasi mendetail mengenai satu buah tiket digital yang dimiliki pengguna.
* Properti:
  * `id` (integer, format: int64)
  * `ticket_code` (string)
  * `qr_code_value` (string, contoh: `"TIX-20260616-000001-7fd9b0c8"`): Nilai mentah yang akan diubah menjadi QR Code untuk dipindai saat di pintu masuk.
  * `status` (string): Status tiket (`active`, `used`, `cancelled`).
  * `holder` (`TicketHolder`)
  * `event` (`TicketEventDetail`)
  * `ticket_type` (`TicketTypeMini`)

#### 33. `TicketDetailEnvelope`
* Pembungkus objek `TicketDetail`.
* Properti:
  * `data` (`TicketDetail`)
  * `message` (string)
