# Prosedur Backup dan Restore Database RoomBook

Dokumen ini menjelaskan langkah pencadangan dan pemulihan data MariaDB pada kluster Kubernetes RoomBook.

## 1. Membuat Backup Database

Ekspor seluruh tabel dan isi database `roombook_db` ke berkas SQL lokal:

```bash
kubectl exec -n roombook roombook-db-0 -- sh -c \
  'mariadb-dump -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE"' > backup-roombook.sql
ls -lh backup-roombook.sql
```

## 2. Simulasi Kehilangan Data

Hapus baris pengujian pada tabel `bookings` untuk memverifikasi kondisi sebelum pemulihan:

```bash
kubectl exec -n roombook roombook-db-0 -- sh -c \
  'mariadb -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE" -e "DELETE FROM bookings WHERE purpose=\"UJI-PERSISTENCE-UAS\";"'
```

## 3. Restore Database dari Berkas Backup

Pulihkan struktur dan data dari berkas `backup-roombook.sql` ke pod `roombook-db-0`:

```bash
kubectl exec -i -n roombook roombook-db-0 -- sh -c \
  'mariadb -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE"' < backup-roombook.sql
```

## 4. Verifikasi Hasil Pemulihan

Periksa kembali isi tabel `bookings` untuk memastikan data yang terhapus telah kembali:

```bash
kubectl exec -n roombook roombook-db-0 -- sh -c \
  'mariadb -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE" -e "SELECT id, user_id, equipment_id, time_slot, purpose, status FROM bookings;"'
```
