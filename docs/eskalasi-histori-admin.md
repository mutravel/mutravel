# Penyempurnaan Eskalasi Admin — Laporan Histori Percakapan

Arahan Yang Mulia, 12 Des 2026: saat eskalasi, tampilkan log/histori
percakapan dan laporkan ke nomor admin, agar admin langsung tahu apa yang
ditanyakan calon jamaah.

## Prinsip
- Setiap pesan masuk & keluar dicatat bot ke tabel `mu_chat_log`
  (nomor, arah, pengirim: jamaah/bot/admin/mitra, isi, waktu).
- Saat eskalasi terjadi, bot mengirim ke nomor admin creator DUA bagian:
  1. **Kartu eskalasi** — siapa, alasan, paket diminati, mitra (nama + HP)
  2. **Histori percakapan** — 20 pesan terakhir, urut waktu, berstempel jam WIB
- Salinan histori yang dilaporkan disimpan di baris `mu_eskalasi.histori`
  (jsonb), jadi laporan bisa ditelusuri ulang persis seperti yang admin terima.
- Histori hanya dikirim ke nomor admin, tidak pernah ke calon jamaah lain.
  Tabel mu_chat_log & mu_eskalasi terkunci RLS (hanya service_role bot).

## Pemicu eskalasi (semuanya membawa histori)
Ketik CS/ADMIN · DAFTAR · pertanyaan di luar database (haji rinci, DP,
syarat dokumen, refund) · nego harga · komplain · Tanya Pembimbing (menu
5.4) · pendaftaran mitra baru.

## Contoh laporan ke admin

Pesan 1 — kartu eskalasi:
```
🔔 ESKALASI MU TRAVEL
Dari: Bpk. Ahmad — 62812xxxxxxx
Alasan: tanya DP & cicilan (di luar database)
Paket diminati: Sya'ban Jakarta 9 Hari, 10 Jan 2027
Mitra: Ibu Siti — 62813xxxxxxx
Waktu: Sabtu, 12 Des 2026 16.30 WIB

AI berhenti untuk nomor ini.
Balas chat ini untuk relay ke jamaah,
ketik !selesai 62812xxxxxxx bila sudah beres.
Histori percakapan menyusul di bawah 👇
```

Pesan 2 — histori:
```
📜 HISTORI PERCAKAPAN
Bpk. Ahmad — 62812xxxxxxx (8 pesan terakhir)

[16.24] Jamaah: !menu
[16.24] Bot: SELAMAT DATANG CALON JAMAAH MU TRAVEL ...
[16.25] Jamaah: 2
[16.25] Bot: PAKET LAYANAN MU TRAVEL ... (6 paket)
[16.26] Jamaah: 1
[16.26] Bot: Umroh Sya'ban Jakarta 9 Hari, hotel Maysan Al Maqam / Hayyah Golden, Quad Rp36.779.000, sisa 26 seat ...
[16.28] Jamaah: DP berapa bang, bisa cicil?
[16.28] Bot: Mohon maaf, info DP akan kami sampaikan melalui admin. Bapak/Ibu kami hubungkan ke admin kami ya 🙏
```

## Aturan tampilan histori
1. Maksimal 20 pesan terakhir; lebih dari itu, yang lama diringkas satu baris
   "(12 pesan sebelumnya tidak ditampilkan, ketik !histori 62812xxxxxxx)".
2. Pesan bot yang panjang (menu, daftar paket) dipotong ringkas dengan "…"
   supaya histori tetap terbaca sekilas; pertanyaan jamaah tampil utuh.
3. Foto/dokumen/voice note dicatat sebagai [foto], [dokumen: nama file],
   [voice note 0:32] — medianya sendiri diteruskan terpisah bila perlu.
4. Bila histori tetap terlalu panjang untuk satu pesan WA, bot memecahnya
   menjadi beberapa pesan berurutan berlabel (1/2), (2/2).
5. Stempel waktu WIB, format [HH.MM]; beda hari diberi penanda tanggal.

## Perintah admin (dari nomor admin creator)
- `!histori 62812xxxxxxx` — minta histori lengkap nomor itu (50 pesan terakhir)
- `!selesai 62812xxxxxxx` — eskalasi selesai, AI aktif lagi untuk nomor itu
- `!eskalasi` — daftar eskalasi yang masih menunggu/ditangani
- Balasan biasa admin sesudah kartu eskalasi = relay ke jamaah (pola vira)

## Retensi
mu_chat_log dibersihkan berkala (usulan: simpan 90 hari), kecuali histori
yang menempel pada baris eskalasi/lead. Jadwal bersih-bersih mengikuti cron
sinkronisasi.
