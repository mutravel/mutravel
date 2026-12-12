# Pengaturan Bot MU Travel via WhatsApp Admin

Keputusan Yang Mulia, 12 Desember 2026: persona, nama panggilan bot, dan
parameter lain bisa disimpan dan di-custom langsung via WhatsApp, seperti
penamaan abang. Bedanya, perintah setup hanya diterima dari nomor admin.

## Prinsip keamanan

- Perintah pengaturan HANYA dari nomor yang terdaftar di `mu_admin`
  (whitelist). Nomor lain yang mengetik perintah yang sama diperlakukan
  sebagai jamaah biasa, tidak ada balasan khusus yang membocorkan perintah.
- Perintah setup hanya lewat japri, tidak di grup.
- Dua tingkat admin:
  - `pemilik` — semua pengaturan, termasuk menambah/menghapus admin.
  - `admin` — persona, sapaan, jam layanan, pesan eskalasi, data mitra.
- Setiap perubahan tercatat di `mu_pengaturan_log`: siapa, kapan, parameter,
  nilai lama, nilai baru. Bisa di-rollback.
- Perubahan persona/nama minta konfirmasi: bot menampilkan pratinjau sapaan
  baru, admin balas `YA` untuk menerapkan, `BATAL` untuk membatalkan.
- Parameter yang boleh diubah dibatasi daftar putih (whitelist) dengan
  validasi bentuk. Admin tidak bisa mengubah aturan inti: jawab hanya dari
  database, larangan mengarang harga, dan kewajiban eskalasi tidak bisa
  dimatikan lewat WA.

## Yang bisa di-custom

| Parameter | Contoh perintah |
|---|---|
| Nama bot | `!set nama Nur` |
| Persona/gaya bicara | `!set persona ramah, sabar, bahasa sederhana, sesekali kutipan pendek` |
| Sapaan pembuka | `!set sapaan Assalamu'alaikum warahmatullahi wabarakatuh` |
| Panggilan default jamaah | `!set panggilan-default Bapak/Ibu` |
| Jam layanan admin | `!set jam 08.00-20.00` |
| Pesan di luar jam | `!set pesan-luar-jam Mohon maaf, admin kami ...` |
| Pesan eskalasi | `!set pesan-eskalasi Baik, kami sambungkan ke admin ...` |
| Tanda tangan penutup | `!set penutup Wassalamu'alaikum, MU Travel Jember` |
| Emoji maks per pesan | `!set emoji 1` |
| Bahasa | `!set bahasa id` |

Panggilan per jamaah tetap seperti rancangan sebelumnya: permintaan khusus
jamaah tersimpan di `mu_panggilan`, admin bisa menimpa dengan
`!panggilan 62812xxxxxxx Umi Siti`.

## Perintah admin

- `!pengaturan` — tampilkan semua pengaturan aktif
- `!set <parameter> <nilai>` — ubah, dengan pratinjau + konfirmasi YA/BATAL
- `!reset <parameter>` — kembalikan ke bawaan
- `!riwayat-pengaturan` — 10 perubahan terakhir
- `!admin tambah 62812xxxxxxx Nama` — khusus pemilik
- `!admin hapus 62812xxxxxxx` — khusus pemilik
- `!admin daftar`

## Penyimpanan

Tabel `mu_pengaturan` (kunci-nilai) + `mu_admin` + `mu_pengaturan_log`
di Supabase project MU Travel. Bot membaca pengaturan saat start dan
menyegarkannya berkala / saat ada perubahan, jadi ganti persona tidak perlu
restart. Skema: `supabase-schema-v6-pengaturan-admin.sql`.

Nilai bawaan disemai dari konsep yang sudah disepakati: sapaan
Bapak/Ibu/Umi/Bunda, bot menyebut dirinya "kami", tanpa kata "abang",
menu `!menu`, eskalasi ke admin creator selama PIC belum tetap.
