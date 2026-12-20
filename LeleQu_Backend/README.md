# LeleQu Backend (NestJS + Prisma + PostgreSQL)

Backend REST API & Real-Time WebSocket (Socket.IO) untuk aplikasi mobile **LeleQu**, mencakup modul operasional inti serta modul **Naya — Pegawai** (`Harvest`, `Employee Dashboard`, `Orders`, dan `Notifications`).

---

## Arsitektur & Modul

| Modul | Prefix Route | Deskripsi |
| --- | --- | --- |
| **Auth** | `/auth` | Login JWT (`POST /auth/login`), profil akun login (`GET /auth/me`) |
| **Users** | `/users` | Manajemen pengguna (khusus Admin/Manager) |
| **Reports** | `/reports` | Laporan operasional & pendapatan |
| **Harvest** | `/harvest` | Pencatatan panen sebagian (`POST /harvest`) & pengajuan panen seluruhnya (`POST /harvest/request`, persetujuan Manager/Admin `PATCH /harvest/request/:id/process`) |
| **Employee Dashboard** | `/employee-dashboard` | Ringkasan dinamis Beranda Pegawai & feed aktivitas terbaru dari database |
| **Orders** | `/orders` | Daftar pesanan masuk (filter status, search, pagination), detail pesanan, pembuatan pesanan (`POST /orders`), dan update status bertahap (`MENUNGGU -> DIPROSES -> SELESAI`) dengan riwayat status |
| **Notifications** | `/notifications` + WS `/notifications` | Notifikasi pesanan baru untuk banner kuning pegawai (REST + Socket.IO event `new_order_notification`) |

---

## Prasyarat

- **Node.js** v20+ (teruji pada v24.14.0)
- **PostgreSQL** v14+

---

## Cara Menjalankan Backend

### 1. Konfigurasi Environment (`.env`)

Salin `.env.example` menjadi `.env` lalu sesuaikan kredensial PostgreSQL Anda:

```env
PORT=3000
HOST=0.0.0.0
DATABASE_URL="postgresql://postgres:postgres@localhost:5432/lelequ_db?schema=public"
JWT_SECRET="lelequ-super-secret-change-me"
JWT_EXPIRES_IN="7d"
CORS_ORIGIN="*"
```

### 2. Install Dependency & Generate Prisma Client

```bash
npm install
npm run prisma:generate
```

### 3. Migrasi Database & Seed Data Awal

Pastikan layanan PostgreSQL aktif dan database `lelequ_db` sudah dibuat, lalu jalankan:

```bash
npx prisma migrate deploy
npm run prisma:seed
```

> Untuk development saat mengubah schema, gunakan `npm run prisma:migrate`.

### 4. Akun Seed Default

| Username | Password | Role | Keterangan |
| --- | --- | --- | --- |
| `bambang` | `bambang123` | `ADMIN` | Akses penuh |
| `manager` | `manager123` | `MANAGER` | Persetujuan panen & pembuatan pesanan |
| `tomo` | `tomo123` | `EMPLOYEE` | Pegawai (ditugaskan ke Kolam A1, A2, B1) |
| `pegawai` | `pegawai123` | `EMPLOYEE` | Pegawai (ditugaskan ke Kolam B1, B2) |

### 5. Menjalankan Server

```bash
# Development (hot-reload)
npm run start:dev

# Production build
npm run build
npm run start:prod
```

---

## Dokumentasi API (Swagger)

Setelah server berjalan, buka Swagger UI pada:

- Lokal komputer: `http://localhost:3000/api/docs`
- Dari perangkat lain di jaringan lokal: `http://<IP-LAN-KOMPUTER>:3000/api/docs`

Klik tombol **Authorize** di Swagger lalu masukkan token `accessToken` hasil `POST /auth/login`.

---

## Konfigurasi Base URL untuk Perangkat Mobile (Flutter)

Server secara default melakukan binding ke `HOST=0.0.0.0` dan mengaktifkan CORS sehingga dapat diakses dari emulator maupun perangkat HP fisik dalam jaringan Wi-Fi/LAN yang sama. **Jangan gunakan `localhost` di perangkat fisik.**

| Target Perangkat | Base URL REST API | URL Socket.IO Notifikasi |
| --- | --- | --- |
| **Perangkat Fisik (Android/iOS via Wi-Fi LAN)** | `http://<IP-LAN-PC>:3000` (misal `http://192.168.1.15:3000`) | `http://<IP-LAN-PC>:3000/notifications` |
| **Android Emulator** | `http://10.0.2.2:3000` | `http://10.0.2.2:3000/notifications` |
| **iOS Simulator** | `http://127.0.0.1:3000` | `http://127.0.0.1:3000/notifications` |

Untuk mengecek IP LAN Windows Anda, jalankan `ipconfig` dan gunakan alamat **IPv4 Address** pada adapter Wi-Fi/Ethernet aktif. Pastikan port `3000` diizinkan di Windows Firewall jika HP fisik tidak dapat menjangkau server.

---

## Integrasi Real-Time Notifikasi (Socket.IO)

- **Namespace**: `/notifications`
- **Autentikasi Handshake**: Kirim JWT di `auth.token` atau header `Authorization: Bearer <token>`
- **Event yang diterima pegawai**:
  - `new_order_notification` — Dipancarkan setiap kali pesanan baru dibuat (`POST /orders`), berisi `{ notificationId, orderId, orderNumber, title, message, customerName, weightKg, totalAmount, isRead, createdAt }` untuk menampilkan **banner kuning pesanan baru**.
  - `harvest_request_updated` — Dipancarkan saat manager menyetujui atau menolak pengajuan panen seluruhnya.
- **Event yang diterima Admin/Manager**:
  - `harvest_request` — Dipancarkan saat pegawai mengirim pengajuan panen seluruhnya.
- **Polling Fallback**: Jika koneksi WebSocket tidak tersedia, frontend dapat memanggil `GET /notifications/latest` atau `GET /notifications/unread-count`.

---

## Daftar Endpoint Utama (Naya — Pegawai)

### Harvest
- `POST /harvest` — Mencatat panen sebagian (`weightKg > 0`, periode tetap aktif)
- `GET /harvest` — Riwayat panen (filter `pondId`, `harvestType`, `confirmationStatus`, pagination)
- `GET /harvest/:id` — Detail panen
- `POST /harvest/request` — Mengajukan panen seluruhnya (status `PENDING_CONFIRMATION`, periode tidak langsung ditutup)
- `GET /harvest/request` — Daftar pengajuan panen seluruhnya
- `GET /harvest/request/:id` — Detail pengajuan panen seluruhnya
- `PATCH /harvest/request/:id/process` — Menyetujui (`APPROVE`) atau menolak (`REJECT`) pengajuan (khusus `ADMIN`/`MANAGER`)

### Employee Dashboard
- `GET /employee-dashboard` — Ringkasan lengkap dashboard pegawai (panen, pesanan, kolam, banner notifikasi, aktivitas terbaru)
- `GET /employee-dashboard/activity` — Daftar aktivitas terbaru pegawai

### Orders
- `POST /orders` — Membuat pesanan baru (`ADMIN`/`MANAGER`, memicu notifikasi pegawai)
- `GET /orders` — Daftar pesanan masuk (`status`, `search`, `page`, `limit`)
- `GET /orders/:id` — Detail pesanan beserta item & riwayat perubahan status
- `PATCH /orders/:id/status` — Update status pesanan (`MENUNGGU -> DIPROSES -> SELESAI`) dalam transaksi DB + mencatat `OrderStatusHistory`

### Notifications
- `GET /notifications` — Daftar notifikasi milik pengguna login
- `GET /notifications/latest` — Notifikasi terbaru + status banner pesanan baru
- `GET /notifications/unread-count` — Jumlah notifikasi belum dibaca
- `GET /notifications/:id` — Detail notifikasi
- `PATCH /notifications/:id/read` — Menandai satu notifikasi sudah dibaca
- `PATCH /notifications/read-all` — Menandai seluruh notifikasi sudah dibaca

---

## Pengujian (Automated Tests)

Jalankan seluruh unit test & HTTP integration test (Jest + Supertest):

```bash
npm test
```
