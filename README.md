# GALATAMA Equipment Detector

Eksperimen pembacaan objek equipment yang benar-benar direplikasi dan terlihat oleh client Roblox untuk membantu overlay GALATAMA.

## Status

**Tahap 1 — diagnostik client-side.** Script ini hanya menginventarisasi objek Tool dan atribut yang terlihat pada karakter pemain. Script tidak mengklaim dapat membaca inventory/backpack pemain lain, data server privat, atau equipment yang tidak direplikasi.

Belum ada pengiriman data ke PC dan belum ada integrasi overlay. Tahap itu baru dibuat setelah hasil diagnostik membuktikan data apa yang tersedia dan mekanisme komunikasi yang sah dapat diuji.

## File

- loader.lua — mengambil dan menjalankan diagnostik dari repository.
- detector.lua — memeriksa objek Tool/atribut yang terlihat pada karakter pemain.
- equipment-schema.json — format data contoh untuk rancangan integrasi berikutnya.

## Cara uji

1. Masuk ke server Fish It yang sama dengan akun pemantau.
2. Jalankan loader.lua melalui executor yang kamu gunakan.
3. Buka console/log executor dan salin hasil yang diawali [GALATAMA-EQUIPMENT].
4. Uji ketika beberapa pemain memakai rod atau memanggil pet, jika objek tersebut terlihat di karakter.
5. Kirim log diagnostik (hapus informasi pribadi yang tidak ingin dibagikan).

## Batasan penting

- Client Roblox tidak otomatis menerima inventory lengkap pemain lain.
- Backpack pemain lain biasanya tidak tersedia untuk client lain; script hanya memeriksa karakter dan objek turunannya yang direplikasi.
- Nama objek/atribut tidak selalu cukup untuk memastikan kategori Rod, Ability, atau Pet.
- Jangan memasukkan password, cookie Roblox, token, atau kunci akun ke script/log.
- Jangan gunakan script untuk bypass kontrol akses atau mengambil data privat.

## Rencana tahap berikutnya

Setelah log diperiksa, kita tentukan apakah ada data yang cukup untuk memetakan Rod, Ability, dan Pet. Baru kemudian dirancang bridge terautentikasi dari HP ke server GALATAMA di PC dan perubahan overlay yang terpisah dari sistem scoring.