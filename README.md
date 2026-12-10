web untuk menghitung determinan aljabar menggunakan ekspansi konfaktor

ui pages ada di folder "...\project-web-aljabar\apps\lib\pages"
pages pertama ada login untuk login, membuat akun, lupa sandi/nama
pages kedua ada wigets menghitung determinan ekspansi konfaktor menghitung 2x2 3x3, ada widgets untuk berlangganan jika free user hanya bisa menghitung 2x2, kalau user yang berlangganan bisa menghitung determinan 3x3
pages ketiga tu ada user kayak data user nama, kata sandi tapi di sensor, ubah sandi, log out, dan bisa merubah foto profil

## Backend dengan Docker Compose

Backend terdiri dari tiga service:

- Flutter Web: `http://localhost:8080`
- Login: `http://localhost:8001/docs`
- Profil: `http://localhost:8002/docs`
- Langganan: `http://localhost:8003/docs`
- PostgreSQL tersedia di host port `5000` dan di jaringan Docker sebagai `db:5432`.
- Skema awal tabel pengguna ada di `database/init.sql`.

Jalankan dari folder proyek. Gunakan `.env` milik login-service sebagai konfigurasi bersama:

```powershell
docker compose --env-file .\services\login-service\.env up -d --build
```

Compose menjalankan PostgreSQL, ketiga API, dan Nginx yang menyajikan hasil build Flutter Web dari `apps/build/web`. Jika folder itu belum ada atau berubah, jalankan `flutter build web` dari folder `apps` terlebih dahulu. Checkout langganan membuka WhatsApp dengan pesan paket Premium Rp100.000 untuk dua bulan; pengguna mengirim bukti pembayaran di chat dan aktivasi tetap dilakukan setelah verifikasi manual. Endpoint ini tidak memproses pembayaran atau mengaktifkan Premium otomatis.

Untuk menampilkan alamat yang bisa dibuka dari HP di jaringan Wi-Fi yang sama, jalankan dari folder proyek:

```powershell
.\scripts\show-mobile-url.ps1
```

Untuk menghentikan service tanpa menghapus data database:

```powershell
docker compose --env-file .\services\login-service\.env down
```

PostgreSQL menjalankan `database/init.sql` otomatis hanya saat volume data masih kosong. Jika volume sudah pernah dipakai, skrip tidak berjalan ulang; jalankan secara manual bila diperlukan:

```powershell
docker compose --env-file .\services\login-service\.env exec -T db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /docker-entrypoint-initdb.d/001_init.sql'
```