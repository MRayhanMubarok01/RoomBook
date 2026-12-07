# Tugas Anggota 1: Cluster dan Networking

## Tanggung jawab

Mengelola akses ke control plane, dua worker, dan bastion. Menyiapkan manifest namespace, workload web, service, kebijakan jaringan, serta alur CI/CD dan pemuatan image ke containerd.

Sebelum menulis manifest atau komentar, muat `antislop` dan `antislop-code`.

## Deliverable

- `k8s/00-namespace.yaml`
- `k8s/01-secret.yaml` berisi placeholder, bukan kredensial asli
- `k8s/02-deployment-web.yaml`
- `k8s/03-service-web.yaml`
- `k8s/04-networkpolicy.yaml`
- `scripts/image-loader.yaml`
- `.github/workflows/ci.yml`
- `.github/workflows/cd.yml`
- `evidence/member1/`

## Konfigurasi wajib

- Deployment `roombook-web` dengan `replicas: 2`
- `podAntiAffinity` memakai `topologyKey: kubernetes.io/hostname`
- Container listen di `8080`
- `readinessProbe` ke endpoint readiness dan `livenessProbe` ke endpoint health
- Service `roombook-web-svc` meneruskan `80` ke `8080`
- NetworkPolicy memilih `app=roombook-db`, mengizinkan ingress hanya dari `app=roombook-web` pada port `3306`
- Secret asli dikelola di kluster, bukan di Git

Flannel tidak menegakkan NetworkPolicy. Enforcement memakai Calico dalam mode `policy-only`. Jika manifest upstream kehilangan izin membaca `clusterinformations`, tambahkan rule RBAC yang diperlukan pada ServiceAccount plugin CNI.

## Alur kerja

1. Verifikasi akses SSH ke bastion, control plane, dan kedua worker.
2. Verifikasi StorageClass `local-path` dan provisioner.
3. Siapkan manifest dan validasi sintaks serta invariant.
4. Pasang enforcement NetworkPolicy bila belum ada.
5. Deploy manifest ke namespace bersama hanya lewat workflow CD.
6. Simpan bukti verifikasi.

## Verifikasi

- Dua pod web `Running` dan berada di dua worker berbeda.
- Port-forward dari bastion berhasil diakses lewat browser.
- Request ke Service dari dalam kluster menampilkan hostname dua pod yang berganti.
- Pod dengan label `app=roombook-web` diizinkan menghubungi database pada port `3306`.
- Pod tanpa label tersebut ditolak.
- CI hijau pada pull request.
- CD manual sukses dan tidak menimpa Secret asli.

## Kriteria diterima

Manifest terbaca oleh Kubernetes, tidak ada perubahan pada namespace lain, bukti verifikasi tersedia, dan konfigurasi tetap berlaku setelah pod dihapus atau di-restart.
