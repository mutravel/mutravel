# Solusi Pembatasan Port Publik Server Bot

Disusun 12 Des 2026 atas perintah Yang Mulia: cek port publik server
masbot + buatkan solusinya. Hasil cek menyusul di bagian bawah.

## Prinsip
Pintu admin tidak boleh terlihat dari internet. Yang boleh publik hanya
layanan yang memang untuk publik, itu pun lewat HTTPS + rate limit.

## Peta layanan dan perlakuan
| Layanan | Port | Kebutuhan akses | Perlakuan |
|---|---|---|---|
| SSH | 22 + 443 | Admin (Yang Mulia + abang) | Kunci saja, password login mati, fail2ban |
| one-api panel | 8080 | Admin saja | Tutup publik; akses via tunnel SSH/Cloudflare Access |
| one-api API /v1 | 8080 | Bot lokal + FORM OCR dari GAS | Bot lokal via localhost; FORM lewat reverse proxy HTTPS khusus path /v1 dengan token + rate limit |
| Dashboard masbot | 5000 | Admin saja | Tutup publik; akses via tunnel |
| gateway / gateway2 | 3001 / 3002 | Bot lokal saja | Localhost saja; /send eksternal nanti via HTTPS + token |
| vira / masbot webhook | 3000 / 5000 | Gateway lokal | Localhost saja |
| Mini web MU | 80/443 | Publik | Cloudflare proxy + rate limit |

## Catatan penting FORM OCR
FORM JP ASPRI memanggil one-api :8080/v1 dari server Google (GAS),
jadi port 8080 tidak bisa ditutup total begitu saja — OCR KTP akan
mati. Jalur benar: domain HTTPS (mis. api.alfalahtbp1.cloud) ->
reverse proxy -> one-api, hanya path /v1 yang diteruskan, panel
/console ditolak dari publik, rate limit per IP, token tetap wajib.
Bonus: foto KTP jadi terenkripsi HTTPS, menutup catatan lama soal
HTTP polos. URL di GAS diganti sekali saat pindah server.

## Urutan pengerjaan aman (tanpa mematikan bot)
1. Inventaris port + firewall saat ini (cek read-only).
2. Pasang fail2ban + pastikan SSH kunci saja.
3. Siapkan jalur admin pengganti dulu (tunnel SSH / Cloudflare Access)
   dan buktikan Yang Mulia bisa masuk panel/dashboard dari jalur itu.
4. Baru tutup 5000, 3000, 3001, 3002 dari publik (bind localhost /
   firewall), uji masbot+vira tetap jalan.
5. Pasang reverse proxy HTTPS untuk /v1 one-api, ganti URL di GAS,
   uji OCR, baru tutup panel 8080 dari publik.
6. Verifikasi dari luar: port admin tidak menjawab, bot tetap
   membalas, OCR tetap jalan. Simpan aturan firewall agar persisten
   setelah reboot/pindah server (masuk paket migrasi).

## Untuk server MU Travel nanti
Sejak hari pertama: hanya SSH berkunci + 80/443 via Cloudflare yang
publik; semua port bot/one-api/dashboard localhost; anti-spam per
nomor; token berkuota; monitoring + alert.

## Hasil cek port publik (12 Des 2026 19.13 WIB, read-only)
Semua layanan mendengarkan di semua alamat (0.0.0.0/*) dan TIDAK ada
firewall: ufw tidak aktif, iptables INPUT kosong policy ACCEPT,
fail2ban tidak aktif, nginx/cloudflared tidak aktif.
Port terbuka ke internet:
- 22 + 443 SSH — PermitRootLogin yes DAN PasswordAuthentication yes
  (root bisa dicoba login password dari mana saja: risiko terbesar)
- 8080 one-api panel + API (docker-proxy)
- 5000 dashboard masbot
- 3001 gateway, 3002 gateway2, 3000 vira
PM2 semua online: gateway, masbot, vira, gateway2.
Tidak ditemukan tanda penyusupan dari cek ini; ini inventaris pintu,
bukan audit log.

Prioritas perbaikan:
1. SSH: matikan PasswordAuthentication (kunci saja), pasang fail2ban.
   Pastikan kunci Yang Mulia + abang terdaftar sebelum dimatikan.
2. Firewall (ufw): default deny, izinkan 22/443, lalu tutup
   3000/3001/3002/5000 dari publik setelah jalur admin pengganti siap.
3. one-api: reverse proxy HTTPS khusus /v1 untuk FORM OCR, panel
   ditutup dari publik, akses panel via tunnel.
4. Simpan konfigurasi ke paket migrasi VPS.
