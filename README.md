# RoomBook

Aplikasi web untuk reservasi peralatan laboratorium. Frontend dan API berjalan dalam satu container ringan. Data disimpan di MariaDB dengan volume persisten, dan seluruh komponen dijalankan di Kubernetes.

## Tumpukan

- Python FastAPI dengan HTML yang dirender di server
- Tailwind CSS
- MariaDB dengan skrip inisialisasi otomatis
- Manifest Kubernetes untuk workload, service, kebijakan jaringan, dan penyimpanan persisten
- GitHub Actions untuk validasi dan deploy manual

## Fitur

Dashboard menampilkan statistik penggunaan. Pengguna dapat membuat, mengubah, dan membatalkan reservasi. Administrator dapat melihat dan mengelola reservasi semua pengguna.

Aturan kerja, akses kluster, dan alur kolaborasi ada di `AGENTS.md`. Rencana teknis ada di `docs/plans.md`.
