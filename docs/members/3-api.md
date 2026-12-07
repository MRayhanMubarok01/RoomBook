# Tugas Anggota 3: API dan Autentikasi

## Tanggung jawab

Membangun REST API dan autentikasi dalam satu container bersama frontend. API menjadi satu-satunya jalan masuk ke data database.

Sebelum menulis kode atau komentar, muat `antislop` dan `antislop-code`.

## Deliverable

- `app/`
- `Dockerfile`
- `requirements.txt`
- `evidence/member3/`

## Endpoint

- `POST /api/login`: menerima username dan kata sandi, mengembalikan sesi
- `POST /api/logout`: mengakhiri sesi
- `GET /api/equipments`: daftar alat beserta status
- `GET /api/bookings`: booking milik user, atau semua booking untuk admin
- `POST /api/bookings`: membuat reservasi
- `PUT /api/bookings/{id}`: mengubah jadwal atau alat
- `DELETE /api/bookings/{id}`: membatalkan atau menghapus booking
- `GET /api/stats`: statistik penggunaan
- `GET /api/health`: liveness
- `GET /api/readyz`: readiness dengan pengecekan database

Setiap respons API menyertakan identitas pod yang melayani request supaya load balancing dapat dibuktikan.

## Aturan bisnis

- Bentrok dihindari dengan memeriksa overlap jadwal pada alat yang sama: `start < existing_end` dan `end > existing_start`.
- user hanya melihat dan mengubah booking miliknya.
- admin melihat dan menghapus booking milih user mana pun.
- Status alat di UI harus dihitung dari booking aktif, bukan dari nilai statis.
- Perubahan booking tidak boleh membuat alat lain bentrok.
- Kredensial dibaca dari lingkungan yang berasal dari Secret, bukan dari kode.

## Kontrak data

Permintaan booking memuat `equipment_id`, `start`, `end`, dan `purpose`. Respons booking memuat `id`, `equipment_id`, `equipment`, `start_time`, `end_time`, `purpose`, `status`, dan `username`. Statistik memuat total alat, jumlah booking aktif, persentase utilisasi, dan data per alat untuk grafik.

## Verifikasi

- Login user dan admin berhasil dengan kredensial seed.
- Dua booking dengan jadwal bertabrakan menghasilkan penolakan.
- User tidak dapat mengubah booking user lain.
- Admin dapat melihat dan menghapus booking siapa pun.
- Endpoint health dan readiness merespons sesuai kondisi database.
- Identitas pod berubah ketika permintaan dilayani oleh replika berbeda.

## Kriteria diterima

Kontrak respons stabil dipakai UI. Tidak ada kredensial hardcode. Penolakan bentrok dan otorisasi dapat dibuktikan dengan curl atau Postman.

## Dependensi

Bergantung pada skema `docs/members/2-database.md` dan dikonsumsi oleh `docs/members/4-ui.md`.
