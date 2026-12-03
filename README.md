# RoomBook

Lab Equipment Booking. Repo kerja kelompok 4 orang.

Repo ini baru dibuat. Kode aplikasi belum ada. Setiap anggota mengerjakan bagiannya masing-masing lewat branch sendiri.

## Pembagian tugas

| Anggota | Fokus | Bukti individu |
| --- | --- | --- |
| 1 | Lead Architect & Kubernetes Cluster Ops. Manifest Namespace, Deployment 2 replika dengan podAntiAffinity, Service, NetworkPolicy. Akses kluster lewat cc2cp, cc2wk1, cc2wk2, dan bastion cc2. | Demo load balancing antar 2 pod, uji kubectl port-forward, uji blokir koneksi ilegal lewat NetworkPolicy. |
| 2 | Database & Persistence Engineer. init.sql, seeding admin_lab dan mhs_budi, MariaDB, Secret, PVC local-path. | Hapus pod aplikasi dan database, lalu buktikan data booking tetap ada di PV. |
| 3 | Backend API & Auth Developer. /api/login, /api/equipments, /api/bookings POST/PUT/DELETE, /api/stats, /api/health, hostname di setiap respons API. | curl atau Postman untuk uji bentrok jadwal dan otorisasi admin versus user. |
| 4 | Frontend UI/UX & Dashboard Developer. Katalog kartu, modal booking dan reschedule, tabel riwayat, dashboard statistik, dokumentasi arsitektur IaaS/PaaS/SaaS dan cloud-native. | Demo alur browser login, booking, ganti, hapus, dan tampilan admin. |

## Aturan branch dan kluster

Branch hanya mengubah file di Git. Branch tidak pernah menimpa kluster secara otomatis. Yang mengubah kluster adalah perintah `kubectl apply`, `kubectl delete`, dan `kubectl rollout`.

Alur yang dipakai:

1. Setiap anggota buka branch sendiri dari `main`: `member1/cluster`, `member2/db`, `member3/api`, `member4/ui`.
2. Anggota mengerjakan file sesuai bagiannya dan membuat pull request ke `main`.
3. Setelah PR disetujui, Member 1 yang menggabungkan ke `main` dan menjalankan `kubectl apply` ke namespace `roombook`.
4. Anggota lain tidak menjalankan `kubectl apply` ke namespace `roombook` secara langsung.
5. Jika ingin mencoba sendiri sebelum merge, pakai namespace sendiri, misalnya `roombook-db` untuk Member 2, dan beri nama resource yang berbeda supaya tidak bentrok.
6. `kubectl apply` itu idempotent. Apply ulang manifest yang sama aman. Apply dua versi berbeda secara bersamaan menyebabkan versi terakhir yang menang.

Data: PVC bertahan saat pod dihapus. PVC ikut terhapus jika namespace `roombook` dihapus.

Jangan pernah commit kubeconfig, token, password, atau isi Secret asli. Secrets dibuat di kluster, bukan di Git.

## Menghubungkan laptop ke kluster

Semua node bisa diakses lewat Tailscale. Setelah `tailscale up` aktif dan akun mendapat akses, passwordless SSH memakai identitas Tailscale. Tidak perlu password SSH.

Cek kluster tanpa kubeconfig lokal:

```bash
ssh -o BatchMode=yes ifcc2@cc2cp 'kubectl get nodes -o wide'
```

Port-forward untuk dibuka di browser, tanpa kubeconfig lokal:

```bash
ssh -L 8080:127.0.0.1:8080 ifcc2@cc2 \
  "kubectl -n roombook port-forward svc/roombook-web-svc 8080:80"
```

Lalu buka `http://localhost:8080`.

Alternatif lain: Member 1 membuat kubeconfig berskop namespace `roombook` dan membagikannya secara privat. File itu tidak disimpan di repo.

Alamat node:

- `cc2cp`: 172.23.0.82, control plane
- `cc2wk1`: 172.23.0.92, worker
- `cc2wk2`: 172.23.0.102, worker
- `cc2`: bastion LXC

## Verifikasi tiap anggota

1. Member 1: cek 2 pod `roombook-web` berada di worker berbeda, jalankan port-forward, curl berulang dan lihat hostname pod berganti, terapkan NetworkPolicy dan uji akses ilegal.
2. Member 2: `kubectl -n roombook delete pod` untuk DB dan app, lalu cek ulang data booking lewat API atau MariaDB.
3. Member 3: curl endpoint API, kirim dua booking dengan jadwal bentrok, cek respons 409, cek akses user versus admin.
4. Member 4: login sebagai `mhs_budi`, buat booking, ganti jadwal, hapus booking, lalu login sebagai `admin_lab` dan cek semua booking.

## Langkah berikutnya

Member 1 menyiapkan manifest cluster dan kubeconfig berskop. Anggota lain menunggu PR merge sebelum mengaplikasikan perubahan ke namespace bersama.
