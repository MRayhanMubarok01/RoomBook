# AGENTS.md

Instruksi umum untuk agent dan kolaborator. File ini bukan dokumentasi produk. Untuk arsitektur dan cakupan kerja, baca `docs/plans.md` dan manifest yang ada di repository.

## Prinsip

- Periksa kondisi repository dan kluster sebelum mengubah apa pun.
- Perlakukan konfigurasi dan manifest sebagai sumber kebenaran. Jangan mengulang nilai seperti host, akun, alamat, kata sandi, atau nama resource di file ini.
- Satu perubahan logis per commit. Pesan commit memakai gitmoji dan commit ditandatangani.
- Kerja di branch sendiri dan buka pull request. Jangan commit langsung ke branch utama kecuali diminta secara eksplisit.
- Deploy hanya lewat alur CD yang tersedia. Jangan menjalankan perintah apply dari laptop.
- Simpan kredensial di luar Git. File Secret di repository hanya placeholder.
- Simpan bukti verifikasi di direktori evidence milik sendiri dan redaksi data sensitif sebelum commit.
- Tulis singkat dan konkret. Hindari em dash, emoji, dan klaim tanpa bukti.

## Kolaborasi

Setiap kontributor memiliki layer sendiri. Konfirmasi lewat pull request sebelum mengedit file di luar layer Anda. Konflik diselesaikan di Git, bukan di kluster.

Gunakan namespace uji milik sendiri untuk eksperimen. Namespace bersama hanya diubah setelah perubahan di-merge dan melalui alur deploy yang disetujui. Branch hanya mengubah file. Yang mengubah kluster adalah perintah deploy.

Pemilik repository menentukan siapa yang boleh me-merge dan kapan deploy dilakukan. Ikuti keputusan itu, bukan inisiatif pribadi.

## Akses

Akses simpul memakai identitas Tailscale dari akun masing-masing, bukan kata sandi atau kunci bersama. Periksa status koneksi sebelum bekerja. Jika akses belum tersedia, minta hak akses kepada pemilik repository.

Jalankan perintah kubectl hanya dari host yang sudah memiliki kubeconfig yang berhak. Jangan menyalin kubeconfig atau token ke repository.

## CI dan CD

CI memvalidasi perubahan pada pull request. CD berjalan manual dan hanya setelah persetujuan. Jangan mengubah pemicu CD tanpa persetujuan.

Deploy tidak meng-apply file Secret placeholder supaya kredensial asli tidak tertimpa. Jika perubahan menyentuh skema atau kredensial, koordinasikan dengan pemilik layer database terlebih dahulu.

## Bukti verifikasi

Simpan keluaran perintah, tanggapan API, dan tangkapan layar di direktori evidence milik Anda. Sertakan perintah yang dijalankan dan hasilnya. Jangan menyimpan token, kata sandi, atau kubeconfig di sana.

## Skill antislop

Sebelum membangun atau mengubah antarmuka, muat `antislop` dan `antislop-ui`. Sebelum menulis atau mengubah kode beserta komentarnya, muat `antislop` dan `antislop-code`. Untuk teks prose, muat `no-ai-slop`.

Skill tersebut disertakan di repo pada `.agents/skills/`. OpenCode menemukannya otomatis. Jika agen lain tidak mendukung penemuan skill, baca berkas `SKILL.md` yang relevan langsung.

Skill `ponytail` juga disertakan. Muat sebelum mengubah kode supaya perubahan tetap sekecil mungkin dan tidak menambah kompleksitas tanpa kebutuhan.

Terapkan aturan inti jika skill tidak tersedia. Setiap keputusan visual, komentar, atau kalimat harus memiliki alasan yang dapat ditulis satu baris. Hapus dekorasi tanpa fungsi. Jangan memakai emoji, em dash, angka buatan, atau klaim tanpa bukti. Jalankan delivery gate sebelum menyerahkan hasil UI.

Mode DURING dipakai saat membangun. Mode AFTER dipakai saat mengaudit hasil yang sudah ada. Ikuti mode yang dipilih pemilik sesi.
