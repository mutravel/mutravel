# Kapasitas Server Masbot untuk Bot CS MU Travel

Dicek langsung (read-only) 12 Des 2026 18.40 WIB atas perintah Yang Mulia.
Server: VPS Rumahweb 103.253.212.124, 1 vCPU, RAM 961 MB, swap 2 GB, disk 20 GB.

## Kondisi saat dicek
- Uptime 4 hari 4 jam, load average 0,34 / 0,12 / 0,03 (CPU santai)
- RAM: terpakai 611 MB, tersedia (available) 350 MB, bebas 177 MB + cache 323 MB
- Swap: terpakai 145 MB dari 2.047 MB (buffer masih besar)
- Disk: terpakai 11 GB, sisa 8,5 GB (55%)
- PM2: gateway 95 MB, masbot 76 MB, vira 50 MB, gateway2 79 MB (total ±300 MB)
- Docker one-api: ±61 MB
- Terbesar di luar bot: systemd-journal 129 MB (bisa dihemat dengan vacuum log, belum dilakukan)

## Perkiraan kebutuhan bot CS MU Travel
- Sesi Baileys baru di gateway2: +50–100 MB di proses gateway2
- Proses bot MU Travel sendiri: ±50–80 MB (sekelas vira/masbot)
- Total tambahan: ±120–180 MB
- Mini web: nyaris nol bila hosting di luar (Cloudflare Pages/Vercel/GitHub);
  kecil bila di VPS ini
- Sinkronisasi paket 4x sehari + Supabase: ringan, database di luar server

## Kesimpulan
CUKUP untuk konsep/pilot 1 nomor bot CS MU Travel di server sekarang:
sisa RAM tersedia 350 MB melawan kebutuhan ±120–180 MB, CPU load rendah,
disk longgar, swap 2 GB sebagai bantalan lonjakan.

Catatan kehati-hatian:
1. Ini server 1 GB yang sudah menjalankan masbot + vira + 2 gateway + one-api;
   jam sibuk bersamaan (broadcast masjid, cron, banyak chat) bisa menyentuh swap.
   Swap terpakai 145 MB menunjukkan bantalan itu memang kadang dipakai.
2. Pasang batas memori PM2 (max_memory_restart) untuk bot baru dan rotasi log,
   supaya satu proses bocor tidak menyeret masbot/vira.
3. Hindari beban berat lokal di server ini: OCR/generate gambar tetap lewat API luar.
4. Untuk produksi jangka panjang (mitra banyak, nomor bertambah, atau bot
   musholla ikut masuk), naik ke 4 GB pada pindahan VPS 25 Des 2026 tetap
   rekomendasi — sesuai perbandingan yang sudah dibuat 28 Nov 2026.
