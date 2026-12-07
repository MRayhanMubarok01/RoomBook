# Tugas Anggota 2: Database dan Persistensi

## Tanggung jawab

Merancang skema, seed data, konfigurasi MariaDB, Secret, PVC, StatefulSet, Service, serta prosedur backup dan restore.

Sebelum menulis skrip SQL atau komentar, muat `antislop` dan `antislop-code`.

## Deliverable

- `db/init.sql`
- `k8s/05-configmap-db-init.yaml`
- `k8s/06-pvc-db.yaml`
- `k8s/07-statefulset-db.yaml`
- `k8s/08-service-db.yaml`
- `docs/backup-restore.md`
- `evidence/member2/`

## Skema

`users` menyimpan `id`, `username`, `password_hash`, `full_name`, `role`, dan `is_verified`. Hash kata sandi dibuat di database memakai fungsi hash SHA-256.

`equipments` menyimpan `id`, `code`, `name`, `category`, dan `status available / reserved / maintenance`.

`bookings` menyimpan `id`, `user_id`, `equipment_id`, `time_slot`, `purpose`, `status active / cancelled`, dan `created_at`, dengan foreign key ke `users` dan `equipments`.

## Seed wajib

- `admin_lab`, kata sandi `AdminLab2026!`, role `admin`, terverifikasi
- `mhs_budi`, kata sandi `BudiVerified2026!`, role `user`, terverifikasi
- `FIK LAB-201` status available
- `FIK LAB-302` status available
- `FIK LAB-401` status reserved
- Satu booking aktif sebagai contoh, memakai user dan alat yang sesuai

Seed harus idempoten. Menjalankan ulang init tidak boleh menggandakan data.

## Konfigurasi

- Secret memakai keys `DB_ROOT_PASSWORD`, `DB_USER`, `DB_PASS`
- PVC `pvc-roombook-db` memakai StorageClass `local-path`
- Service `roombook-db-svc` meneruskan port `3306`
- Pod memakai label `app=roombook-db`
- Skrip init dipasang dari ConfigMap ke direktori inisialisasi image pada saat volume masih kosong
- Secret asli dibuat di kluster. File di repo hanya placeholder dan dilewati oleh CD.

## Verifikasi

- PVC `Bound`, StatefulSet `1/1`, pod `Running`.
- Tiga tabel terbentuk dan seed terbaca.
- Pod database dihapus, pod baru terbentuk, data tetap sama.
- Backup dan restore dapat dilakukanmemakai prosedur di `docs/backup-restore.md`.

## Kriteria diterima

Data tidak hilang setelah pod diganti. Kredensial tidak pernah muncul di Git atau evidence. Kontrak kolom sesuai dengan kebutuhan API dan UI.

## Dependensi

API bergantung pada nama kolom dan status yang didefinisikan di sini. Perubahan skema wajib dibahas lewat pull request sebelum di-apply.
