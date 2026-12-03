# Rencana Proyek RoomBook

Dokumen ini menjelaskan arsitektur, pembagian tugas, alur kerja tim, dan urutan demo. Isinya ditujukan untuk dibaca semua anggota. Rincian teknis pribadi tidak disimpan di sini.

## Konvensi proyek

Nama dan port berikut dipakai sebagai acuan bersama:

- Namespace: `roombook`
- Deployment web: `roombook-web`
- Service web: `roombook-web-svc`, port `80 -> 8080`
- Service DB: `roombook-db-svc`, port `3306`
- StatefulSet DB: `roombook-db`
- PVC: `pvc-roombook-db`, StorageClass `local-path`
- Secret: `roombook-db-secret`, keys `DB_ROOT_PASSWORD`, `DB_USER`, `DB_PASS`
- Aplikasi listen di port `8080`
- Label web: `app=roombook-web`
- Label DB: `app=roombook-db`

Skema data:

- `users`: `id`, `username`, `password_hash`, `full_name`, `role`, `is_verified`
- `equipments`: `id`, `code`, `name`, `category`, `status available / reserved / maintenance`
- `bookings`: `id`, `user_id`, `equipment_id`, `time_slot`, `purpose`, `status active / cancelled`, `created_at`

Akun simulasi:

- `admin_lab` / `AdminLab2026!` / `admin`
- `mhs_budi` / `BudiVerified2026!` / `user`

Peralatan awal: `FIK LAB-201` Available, `FIK LAB-302` Available, `FIK LAB-401` Reserved.

## Arsitektur kluster

Kluster memakai Kubernetes v1.37.1 di Ubuntu 26.04.1 LTS dengan runtime `containerd` dan CNI `flannel` pada CIDR `10.244.0.0/24`.

| Host | Alamat | Peran |
| --- | --- | --- |
| `cc2cp` | 172.23.0.82 | Control plane, taint `NoSchedule` |
| `cc2wk1` | 172.23.0.92 | Worker |
| `cc2wk2` | 172.23.0.102 | Worker |
| `cc2` | LXC Ubuntu 24.04.5 LTS | Bastion untuk kubectl dan port-forward |

Flannel tidak menegakkan `NetworkPolicy`. Jika diperlukan pembuktian pemblokiran traffic, gunakan CNI yang mendukung enforcement, misalnya Calico dalam mode `policy-only` di atas flannel.

## Akses kluster

Semua anggota mengakses node lewat Tailscale SSH dengan identitas masing-masing.

```bash
tailscale ssh ifcc2@cc2
tailscale ssh ifcc2@cc2cp
tailscale ssh ifcc2@cc2wk1
tailscale ssh ifcc2@cc2wk2
```

Untuk membuka dashboard di browser lewat bastion:

```bash
ssh -L 8080:127.0.0.1:8080 ifcc2@cc2 \
  "kubectl -n roombook port-forward svc/roombook-web-svc 8080:80"
```

Lalu buka `http://localhost:8080`.

## Pembagian tugas

| Anggota | Fokus | Bukti individu |
| --- | --- | --- |
| 1 | Lead Architect & Kubernetes Cluster Ops. Manifest Namespace, Deployment 2 replika dengan podAntiAffinity, Service, NetworkPolicy. Mengelola akses ke tiga VM dan bastion. | Demo load balancing antar 2 pod, uji kubectl port-forward, uji blokir koneksi ilegal lewat NetworkPolicy. |
| 2 | Database & Persistence Engineer. `init.sql`, seeding akun, MariaDB, Secret, PVC local-path. | Hapus pod DB dan app, lalu buktikan data booking tetap ada di PV. |
| 3 | Backend API & Auth Developer. `/api/login`, `/api/equipments`, `/api/bookings` POST/PUT/DELETE, `/api/stats`, `/api/health`, hostname di setiap respons API. | Uji curl atau Postman untuk bentrok jadwal dan otorisasi admin versus user. |
| 4 | Frontend UI/UX & Dashboard Developer. Katalog kartu, modal booking dan reschedule, tabel riwayat, dashboard statistik, dokumentasi arsitektur. | Demo browser login, booking, ganti, hapus, dan tampilan admin. |

## Alur kerja tim

Satu branch per anggota. Branch contoh: `member1/cluster`, `member2/db`, `member3/api`, `member4/ui`.

1. Anggota mengerjakan file sesuai bagiannya di branch sendiri.
2. Anggota boleh menguji di namespace sendiri, misalnya `roombook-db-test`. Nama resource boleh sama di namespace berbeda.
3. Setelah selesai, buat pull request ke `main`.
4. Satu penanggung jawab deploy yang menggabungkan PR ke `main` dan menjalankan `kubectl apply` ke namespace `roombook`.
5. Anggota lain tidak menjalankan `kubectl apply` ke namespace `roombook` secara langsung.

Branch hanya mengubah file. Yang mengubah kluster adalah `kubectl apply`, `kubectl delete`, dan `kubectl rollout`. Jika dua orang menjalankan `kubectl apply` untuk resource yang sama di namespace yang sama secara bersamaan, versi terakhir yang menang. Git merge menyelesaikan konflik file sebelum perubahan sampai ke kluster.

Data pada PVC bertahan saat pod dihapus. PVC ikut terhapus jika namespace `roombook` dihapus.

Jangan commit kubeconfig, token, atau password asli. Secret asli dibuat di kluster.

## Build image

Containerd menyimpan image secara global per node, bukan per namespace. Satu penanggung jawab yang build dan memuat image ke worker agar tag tidak saling menimpa.

Alur umumnya:

1. Build image di `cc2cp` memakai `podman`.
2. Export image ke file tar.
3. Salin tar ke kedua worker.
4. Muat ke containerd memakai DaemonSet loader sementara.
5. Verifikasi image terdaftar, lalu hapus DaemonSet loader.

Saat development, tiap anggota boleh memakai tag berbeda. Tag final dari `main` adalah `roombook-web:latest`.

## Verifikasi tiap anggota

1. Anggota 1: cek dua pod di worker berbeda, jalankan port-forward, curl berulang untuk melihat hostname pod berganti, uji NetworkPolicy dari pod berlabel dan pod tanpa label.
2. Anggota 2: hapus pod DB dan app, tunggu recreate, cek data booking masih ada.
3. Anggota 3: curl endpoint API, kirim dua booking bentrok untuk melihat respons 409, bandingkan akses admin dan user.
4. Anggota 4: login di browser, buat booking, ganti jadwal, hapus, lalu login sebagai admin dan lihat semua booking.

Simpan bukti di folder `evidence/<nama-anggota>/` setelah membersihkan data sensitif.

## Urutan demo

1. Port-forward dari `cc2`, buka `http://localhost:8080`.
2. Login `mhs_budi`, reservasi FIK LAB-201 jam 10:00 - 12:00, perhatikan hostname pod dan statistik.
3. Ganti ke FIK LAB-302 jam 13:00 - 15:00, lihat LAB-201 kembali Available.
4. Jalankan `kubectl delete pod -n roombook -l app=roombook-web`, refresh browser, aplikasi tetap jalan dan data tidak hilang.
5. Login `admin_lab`, hapus booking, lihat grafik ter-update.
