# Rencana RoomBook

Dokumen ini merangkum rencana kerja dari file `.opencode/plans/UAS - NE  Lab Equipment Booking.txt` dan keputusan yang diusulkan. Belum ada manifest atau kode aplikasi yang di-deploy.

## Sumber kebenaran

File rencana lebih spesifik daripada prompt awal. Nama dan port di bawah ini dipakai sebagai acuan supaya tidak ada dua versi:

- Namespace: `roombook`
- Service web: `roombook-web-svc`, port `80 -> 8080`
- Service DB: `roombook-db-svc`, port `3306`
- PVC: `pvc-roombook-db`, StorageClass `local-path`
- App listen di `8080`
- Secret keys: `DB_ROOT_PASSWORD`, `DB_USER`, `DB_PASS`
- Tabel `users`: `id`, `username`, `password_hash`, `full_name`, `role`, `is_verified`
- Tabel `equipments`: `id`, `code`, `name`, `category`, `status available / reserved / maintenance`
- Tabel `bookings`: `id`, `user_id`, `equipment_id`, `time_slot`, `purpose`, `status active / cancelled`, `created_at`
- Akun: `admin_lab` / `AdminLab2026!` / `admin`, dan `mhs_budi` / `BudiVerified2026!` / `user`
- Alat: `FIK LAB-201` Available, `FIK LAB-302` Available, `FIK LAB-401` Reserved

## Temuan dari file rencana

Kluster berjalan di Ubuntu 26.04.1 LTS, CNI `flannel` dengan CIDR `10.244.0.0/24`, runtime `containerd`. Infrastruktur terdiri dari `cc2cp` sebagai control plane dengan taint `NoSchedule`, dua worker, dan satu LXC `cc2` sebagai bastion tempat `kubectl port-forward` dijalankan.

Flannel tidak menegakkan `NetworkPolicy`. Manifest policy bisa dibuat, tetapi tidak akan memblokir traffic sampai ada CNI yang mendukung enforcement.

## Rekomendasi untuk keputusan terbuka

### 1. NetworkPolicy: Calico mode policy-only

Ini rekomendasi utama. Tanpa enforcement, bukti individu Anggota 1 berupa pemblokiran koneksi ilegal tidak bisa ditunjukkan. Calico `policy-only` menambahkan engine policy di atas flannel. Routing tetap flannel, sehingga namespace lain seperti `saas-lab` dan `uts-g02` tidak perlu diubah IPAM-nya.

Risikonya ada DaemonSet privileged baru di kluster. Jika instalasi gagal, fallback adalah apply manifest NetworkPolicy saja dengan catatan eksplisit di laporan bahwa enforcement tidak aktif. Mengganti flannel penuh tidak disarankan karena berisiko bagi workload lain.

### 2. Akses anggota: bastion cc2 sebagai satu pintu

Semua anggota cukup masuk ke `cc2` lewat Tailscale SSH, lalu menjalankan `kubectl` di sana. Untuk browser:

```bash
ssh -L 8080:127.0.0.1:8080 ifcc2@cc2 \
  "kubectl -n roombook port-forward svc/roombook-web-svc 8080:80"
```

Keuntungannya: tidak ada kubeconfig cluster-admin yang tersebar, tidak ada token di Git, dan ada satu titik masuk. `cc2` belum diverifikasi memiliki `kubectl`. Langkah pertama nanti adalah mengeceknya. Jika tidak ada, pasang `kubectl` di `cc2` atau pakai `cc2cp` sementara.

Kubeconfig berskop bisa dibuat sebagai opsi sekunder untuk anggota yang ingin memakai Lens atau `kubectl` lokal, tetapi bukan alur utama.

### 3. Branch: deployer tunggal, PR dulu, namespace sendiri untuk uji

Branch yang dipakai:

- `main`: hasil PR yang sudah disetujui
- `nisko/dev`: branch pribadi pemilik proyek
- `nisko/cluster`: tugas Anggota 1
- `member2/db`, `member3/api`, `member4/ui`: branch anggota lain

Anggota boleh apply manifest ke namespace sendiri untuk uji, misalnya `roombook-db-test`. Nama resource boleh sama di namespace berbeda. Namespace bersama `roombook` hanya di-apply oleh Anggota 1 setelah PR di-merge ke `main`.

Branch tidak pernah menimpa kluster. Yang menimpa kluster adalah `kubectl apply` atau `kubectl delete` yang dijalankan dua orang ke resource yang sama di namespace yang sama. Git merge menyelesaikan konflik file sebelum apply.

### 4. Build image: Anggota 1 yang pegang

Image di containerd bersifat global per node, bukan per namespace. Jika tiap anggota build tag `latest`, tag itu saling menimpa di worker.

Alurnya:

- Anggota 3 dan 4 commit kode ke branch mereka.
- Anggota 1 build di `cc2cp` dengan `podman`, lalu memuat tar image ke containerd di kedua worker lewat DaemonSet loader sementara.
- Saat development boleh pakai tag `roombook-web:member3` atau `roombook-web:member4`.
- Tag final dari `main` adalah `roombook-web:latest`.

## Rencana kerja Anggota 1

### Fase 0, verifikasi

1. SSH passwordless ke `cc2`, `cc2cp`, `cc2wk1`, `cc2wk2`.
2. Cek `kubectl` dan akses ke API server dari `cc2`.
3. Cek image yang sudah ter-cache di node, terutama `mariadb` dan `nginx`.
4. Cek status StorageClass `local-path` dan provisioner.

### Fase 1, branch dan manifest

Buat branch `nisko/cluster` dari `nisko/dev`, lalu tulis manifest:

- `00-namespace.yaml`: namespace `roombook`
- `01-secret.yaml`: placeholder Secret dengan keys `DB_ROOT_PASSWORD`, `DB_USER`, `DB_PASS`. Nilai asli tidak di-commit
- `02-deployment-web.yaml`: `replicas: 2`, `podAntiAffinity` dengan `topologyKey: kubernetes.io/hostname`, container port `8080`, readinessProbe `/readyz`, livenessProbe `/healthz`
- `03-service-web.yaml`: `roombook-web-svc`, `80 -> 8080`
- `04-networkpolicy.yaml`: hanya `app=roombook-web` ke `roombook-db-svc:3306`
- Workload sementara `nginx:alpine` yang menampilkan hostname, untuk membuktikan load balancing sebelum image aplikasi ada

### Fase 2, enforcement NetworkPolicy

Jika disetujui: pasang Calico `policy-only`, verifikasi pod Calico `Running`, lalu uji policy sebelum app di-deploy.

Jika tidak disetujui: manifest saja di-apply, dan laporan mencatat bahwa blokir tidak aktif karena flannel.

### Fase 3, apply dan verifikasi

1. Apply manifest ke `roombook` dari `cc2` atau `cc2cp`.
2. `kubectl -n roombook get pods -o wide` harus menunjukkan 2 pod di 2 worker berbeda.
3. Port-forward dari `cc2`, curl berulang, hostname harus berganti.
4. Uji NetworkPolicy: pod dengan label `app=roombook-web` boleh `nc -zv roombook-db-svc 3306`, pod lain harus gagal.
5. Simpan output di `evidence/member1/`.

### Fase 4, integrasi

Setiap PR dari anggota 2, 3, 4 di-review lalu di-merge ke `main`. Setelah merge, Anggota 1:

- build image final
- apply manifest gabungan
- `kubectl -n roombook rollout restart deployment/roombook-web` jika ConfigMap atau Secret berubah
- menjalankan ulang verifikasi load balancing

## Kontrak untuk anggota lain

| Anggota | Branch | Fokus | Namespace uji |
| --- | --- | --- | --- |
| 1 | `nisko/cluster` | Manifest namespace, deployment, service, NetworkPolicy, akses kluster | `roombook` setelah merge |
| 2 | `member2/db` | `init.sql`, Secret, PVC, StatefulSet DB | `roombook-db-test` |
| 3 | `member3/api` | `app/`, `Dockerfile`, `requirements.txt` | `roombook-api-test` |
| 4 | `member4/ui` | Template HTML/CSS/JS, dokumentasi arsitektur | `roombook-ui-test` |

Catatan Anggota 2: ikuti skema persis dari file rencana, termasuk `full_name`, `is_verified`, `category`, status `maintenance`, dan `time_slot`.

Catatan Anggota 3: setiap respons API menyisipkan hostname pod. Endpoint minimal: `/api/login`, `/api/equipments`, `/api/bookings` POST/PUT/DELETE, `/api/stats`, `/api/health`.

Catatan Anggota 4: status alat berubah dinamis saat booking dibuat, diganti, atau dihapus. Demo di section 5 bergantung pada itu.

## Urutan demo sesuai file rencana

1. Port-forward dari `cc2`, buka `http://localhost:8080`.
2. Login `mhs_budi`, reservasi FIK LAB-201 jam 10:00 - 12:00, lihat hostname pod dan statistik bertambah.
3. Ganti ke FIK LAB-302 jam 13:00 - 15:00, lihat LAB-201 kembali Available.
4. `kubectl delete pod -n roombook -l app=roombook-web`, refresh browser, aplikasi tetap jalan dan data tidak hilang.
5. Login `admin_lab`, hapus booking, lihat grafik ter-update.

## Status keputusan

- NetworkPolicy: menunggu konfirmasi Calico `policy-only` versus manifest saja
- Collaborator GitHub: menunggu username anggota lain
- Akses `cc2`: belum diverifikasi
