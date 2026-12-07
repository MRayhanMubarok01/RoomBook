# Rencana Proyek RoomBook

File ini adalah satu-satunya rencana induk. Rincian per anggota ada di `docs/members/`, supaya tidak menumpuk di satu dokumen.

## Ringkasan

RoomBook adalah aplikasi reservasi peralatan laboratorium. Frontend dan API berjalan dalam satu container. MariaDB menyimpan data pada volume persisten. Semua komponen berada di namespace `roombook` pada kluster Kubernetes yang memakai flannel dan Calico untuk enforcement NetworkPolicy.

## Arsitektur dan konvensi

- Namespace: `roombook`
- Web: Deployment `roombook-web`, Service `roombook-web-svc` `80 -> 8080`, label `app=roombook-web`
- Database: StatefulSet `roombook-db`, Service `roombook-db-svc` `3306`, PVC `pvc-roombook-db`, label `app=roombook-db`
- Secret: `roombook-db-secret`, keys `DB_ROOT_PASSWORD`, `DB_USER`, `DB_PASS`
- Aplikasi listen di `8080`
- StorageClass: `local-path`
- Container image final: `roombook-web:latest`

Skema data:

- `users`: `id`, `username`, `password_hash`, `full_name`, `role`, `is_verified`
- `equipments`: `id`, `code`, `name`, `category`, `status available / reserved / maintenance`
- `bookings`: `id`, `user_id`, `equipment_id`, `time_slot`, `purpose`, `status active / cancelled`, `created_at`

Akun simulasi dan peralatan awal mengikuti seed pada `docs/members/2-database.md`.

## Daftar tugas per anggota

| Anggota | Dokumen | Fokus |
| --- | --- | --- |
| 1 | `docs/members/1-cluster.md` | Cluster, networking, kebijakan jaringan, CI/CD, image loading |
| 2 | `docs/members/2-database.md` | Skema, seed, Secret, PVC, StatefulSet, backup dan restore |
| 3 | `docs/members/3-api.md` | REST API, autentikasi, otorisasi, bentrok jadwal, metrik |
| 4 | `docs/members/4-ui.md` | Dashboard satu halaman, katalog, modal booking, tabel, dokumentasi arsitektur |

Setiap dokumen memuat deliverable, langkah kerja, perintah verifikasi, dan kriteria diterima.

## Alur kerja tim

1. Setiap anggota bekerja di branch sendiri dan mengedit hanya file yang menjadi tanggung jawabnya.
2. Eksperimen memakai namespace uji sendiri. Nama resource boleh sama di namespace berbeda.
3. Perubahan masuk ke `main` lewat pull request.
4. Satu penanggung jawab deploy yang me-merge dan menjalankan deploy lewat workflow CD.
5. Anggota lain tidak menjalankan deploy ke namespace bersama secara langsung.

Branch hanya mengubah file. Yang mengubah kluster adalah deploy yang disetujui. Git merge menyelesaikan konflik file sebelum perubahan sampai ke kluster.

## CI, CD, dan image

CI memvalidasi sintaks YAML dan invariant manifest pada pull request. CD berjalan manual lewat `workflow_dispatch` dan meng-apply semua manifest kecuali file Secret placeholder.

Image dibangun di control plane memakai `podman`, diekspor ke tar, disalin ke worker, lalu dimuat ke containerd lewat DaemonSet loader sementara. Tag development boleh berbeda per anggota. Tag final adalah `roombook-web:latest`.

## Urutan demo terpadu

1. Buka dashboard lewat port-forward dari bastion.
2. Login sebagai user terverifikasi, buat reservasi, amati hostname pod dan statistik.
3. Ganti jadwal atau alat, lihat status alat berubah.
4. Hapus pod web, pastikan aplikasi tetap jalan dan data tidak hilang.
5. Login sebagai admin, lihat dan hapus booking milih user mana pun.
6. Tampilkan bukti per anggota dari direktori `evidence/`.

## Aturan bersama

- Kredensial asli tidak masuk Git. File Secret di repo hanya placeholder.
- Bukti verifikasi disimpan di `evidence/<nama-anggota>/` dan dibersihkan dari data sensitif.
- Perubahan skema atau kontrak API harus dikomunikasikan ke anggota yang terdampak lewat pull request.
- Status alat di UI harus berasal dari data booking aktif, bukan nilai statis.
