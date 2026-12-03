# AGENTS.md

Instruksi untuk agent dan anggota tim yang bekerja di repo RoomBook.

## Repo

- Remote privat: `https://github.com/NiskoDT/RoomBook`
- Akun GitHub: `NiskoDT`
- Branch utama: `main`
- Branch pribadi: `nisko/dev`
- Branch Anggota 1: `nisko/cluster`
- Branch lain: `member2/db`, `member3/api`, `member4/ui`

Aturan branch: jangan commit langsung ke `main`. Buat PR, lalu Anggota 1 yang merge. Namespace bersama `roombook` hanya di-apply oleh Anggota 1 setelah merge. Anggota lain boleh menguji di namespace sendiri.

## Akses kluster lewat Tailscale

Semua host berada di tailnet yang sama. SSH passwordless berjalan memakai identitas Tailscale, bukan password atau SSH key tambahan. Gunakan `-o BatchMode=yes` supaya tidak ada prompt interaktif.

Dari laptop anggota:

```bash
# Bastion LXC, pintu utama untuk kubectl dan port-forward
tailscale ssh ifcc2@cc2
ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new ifcc2@cc2

# Control plane
tailscale ssh ifcc2@cc2cp
ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new ifcc2@cc2cp

# Worker 1
tailscale ssh ifcc2@cc2wk1
ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new ifcc2@cc2wk1

# Worker 2
tailscale ssh ifcc2@cc2wk2
ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new ifcc2@cc2wk2
```

Sebelum mulai kerja, pastikan `tailscale up` aktif dan status menampilkan node `cc2`, `cc2cp`, `cc2wk1`, `cc2wk2`.

Cek cepat dari laptop:

```bash
ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new ifcc2@cc2cp 'kubectl get nodes -o wide'
```

## Topologi kluster

| Host | Alamat | Peran |
| --- | --- | --- |
| `cc2cp` | 172.23.0.82 | Control plane, taint `NoSchedule` |
| `cc2wk1` | 172.23.0.92 | Worker |
| `cc2wk2` | 172.23.0.102 | Worker |
| `cc2` | LXC Ubuntu 24.04.5 LTS | Bastion, jump host, tempat port-forward |

Kluster: Kubernetes v1.37.1, runtime `containerd`, CNI `flannel` dengan CIDR `10.244.0.0/24`, StorageClass `local-path`.

Flannel tidak menegakkan `NetworkPolicy`. Rencana enforcement memakai Calico mode `policy-only` di atas flannel.

## Perintah kubectl yang sering dipakai

Jalankan dari `cc2` setelah `kubectl` tersedia di sana. Jika belum, pakai `cc2cp` sementara.

```bash
kubectl get nodes -o wide
kubectl -n roombook get pods -o wide
kubectl -n roombook get pvc
kubectl -n roombook get svc
kubectl -n roombook get networkpolicy
kubectl -n roombook logs -l app=roombook-web --tail=100
kubectl -n roombook delete pod -l app=roombook-web
kubectl -n roombook rollout status deployment/roombook-web
```

Port-forward ke browser:

```bash
ssh -L 8080:127.0.0.1:8080 ifcc2@cc2 \
  "kubectl -n roombook port-forward svc/roombook-web-svc 8080:80"
```

Lalu buka `http://localhost:8080`.

## Konvensi nama

Pakai nama ini persis supaya manifest anggota tidak bentrok:

- Namespace: `roombook`
- Deployment web: `roombook-web`
- Service web: `roombook-web-svc`, `80 -> 8080`
- Service DB: `roombook-db-svc`, `3306`
- StatefulSet DB: `roombook-db`
- PVC: `pvc-roombook-db`
- Secret: `roombook-db-secret`, keys `DB_ROOT_PASSWORD`, `DB_USER`, `DB_PASS`
- Label app web: `app=roombook-web`
- Label app DB: `app=roombook-db`

Aplikasi harus listen di port `8080`.

## Build dan load image

`podman` tersedia di `cc2cp`. Worker tidak punya `podman`, dan socket containerd hanya bisa ditulis oleh root. Alur yang dipakai:

1. Build di `cc2cp`: `podman build -t docker.io/library/roombook-web:latest .`
2. Export: `podman save docker.io/library/roombook-web:latest -o /tmp/roombook-web.tar`
3. Salin tar ke `/tmp` di kedua worker.
4. Apply DaemonSet loader dari `scripts/image-loader.yaml`.
5. Di setiap pod loader, jalankan `chroot /hostroot /usr/bin/ctr --address /run/containerd/containerd.sock -n k8s.io images import /tmp/roombook-web.tar`
6. Verifikasi dengan `ctr -n k8s.io images ls | grep roombook-web`, lalu hapus DaemonSet loader.

Tag development boleh `roombook-web:member3` dan `roombook-web:member4`. Tag final dari `main` adalah `roombook-web:latest`.

## Keamanan dan kebersihan repo

- Jangan commit kubeconfig, token, ServiceAccount token, atau password asli.
- Secret asli dibuat di kluster, bukan di Git. Manifest Secret di repo hanya placeholder.
- `.gitignore` sudah mengabaikan `kubeconfig-*.yaml`, `*.kubeconfig`, `*.tar`, `.opencode/`, `__pycache__/`, dan `.kube/`.
- Jangan hapus namespace `roombook` tanpa konfirmasi. PVC `pvc-roombook-db` ikut terhapus saat namespace dihapus.
- `kubectl delete pod` aman untuk uji ketahanan. Data tetap ada di PV.
- `kubectl apply` ulang manifest yang sama aman. Apply dua versi berbeda secara bersamaan membuat versi terakhir menang.
- Simpan bukti verifikasi di `evidence/<member>/`. Bersihkan token atau password dari screenshot sebelum commit.

## Gaya tulis

Tulis singkat dan konkret. Hindari em dash, emoji, kata berlebihan, dan klaim tanpa bukti. Angka yang ditulis harus berasal dari perintah yang benar-benar dijalankan.
