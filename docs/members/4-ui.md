# Tugas Anggota 4: Dashboard Web UI

## Tanggung jawab

Membangun antarmuka satu halaman yang menampilkan katalog alat, statistik, dan manajemen booking. UI memakai API dari Anggota 3 dan tidak mengakses database langsung.

Sebelum mengerjakan UI, muat `antislop` dan `antislop-ui`. Jalankan delivery gate UI sebelum mengirim pull request.

## Deliverable

- Template HTML dan aset frontend dalam `app/`
- Dokumentasi arsitektur IaaS, PaaS, SaaS, serta tren cloud-native dan container orchestration
- `evidence/member4/`

## Struktur halaman

### Navbar

Menampilkan nama produk, hostname pod yang melayani halaman, identitas user, peran, dan tombol logout. Hostname wajib terlihat supaya load balancing dapat dibuktikan saat demo.

### Panel statistik

Menampilkan empat kartu: total equipment, active bookings, utilization rate, dan status penyimpanan persisten. Persentase utilisasi dihitung dari jumlah booking aktif dibagi total equipment. Di bawah kartu ada grafik batang sederhana yang menunjukkan jumlah booking aktif per alat.

### Katalog

Grid kartu untuk setiap alat. Setiap kartu menampilkan kode, nama, kategori, dan badge status. Alat tersedia memakai tombol Reserve. Alat yang sedang dipesan atau maintenance memakai tombol View yang menampilkan detail booking aktif.

Status kartu harus berasal dari data booking aktif, bukan nilai statis, supaya perubahan langsung terlihat setelah reservasi dibuat, diubah, atau dihapus.

### Manajemen booking

Tabel berisi daftar booking aktif. Setiap baris memuat alat, jadwal, tujuan, dan aksi. Aksi terdiri dari Update untuk mengubah jam atau menukar alat, serta Delete untuk membatalkan. Tampilan admin menambahkan kolom username dan mengizinkan penghapusan booking milih user mana pun.

### Modal

- Modal booking berisi pilihan alat, waktu mulai, waktu selesai, dan tujuan.
- Modal view menampilkan detail booking aktif pada suatu alat.
- Modal dapat ditutup dengan tombol close atau Escape.

## State yang wajib ada

- Kosong: belum ada booking aktif
- Memuat: saat permintaan API berjalan
- Error: saat API menolak permintaan, termasuk bentrok jadwal
- Berhasil: setelah reservasi dibuat, diubah, atau dihapus

## Perilaku dan batasan

- Satu halaman, responsif dari layar kecil sampai desktop
- Semua tombol memiliki aksi nyata
- Teks dapat dibaca dengan kontras yang cukup
- Elemen interaktif dapat dicapai dengan keyboard
- Tidak ada kredensial atau token yang ditulis ke markup
- Grafik dan statistik berasal dari respons API, bukan angka buatan

## Alur demo

1. Login sebagai user terverifikasi.
2. Pilih alat tersedia, buat reservasi, amati statistik dan perubahan status kartu.
3. Ubah jadwal atau tukar alat, amati status lama kembali tersedia.
4. Hapus reservasi, amati grafik kembali berubah.
5. Login sebagai admin, lihat seluruh booking, hapus booking milik user lain.

## Kriteria diterima

Alur demo dapat dijalankan dari browser tanpa error konsol. Perubahan data langsung tercermin pada kartu, tabel, dan grafik. Dokumentasi arsitektur menjelaskan peran IaaS, PaaS, SaaS, dan orkestrasi container dalam konteks proyek ini.

## Dependensi

Bergantung pada kontrak API di `docs/members/3-api.md` dan skema data di `docs/members/2-database.md`.
