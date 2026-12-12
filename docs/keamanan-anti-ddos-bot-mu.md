# Keamanan Bot CS MU Travel — Anti Iseng / DDoS

Kekhawatiran Yang Mulia (12 Des 2026): developer web MU Travel yang
sudah ada bisa mengisengi bot, misalnya membombardir dengan DDoS.

## Peta ancaman yang realistis
1. Banjir chat WhatsApp ke nomor bot (spam ribuan pesan) — menghabiskan
   kuota AI, membuat bot lambat, risiko nomor kena batasan WhatsApp.
2. Banjir request ke port publik VPS (panel one-api :8080, status bot,
   mini web) — server 1-2GB mudah tumbang oleh flood sederhana.
3. DDoS jaringan ke IP VPS — di luar kemampuan server kecil; andalannya
   proteksi penyedia (Rumahweb mengklaim DDoS protection) + Cloudflare
   untuk web.
4. Penyalahgunaan token/API bila bocor — kuota AI habis, biaya naik.

## Pertahanan berlapis
1. PISAH SERVER: bot MU di VPS sendiri (paket M 2GB Rp120rb/bln yang
   memang ditagihkan ke MU), jangan satu server dengan masbot/vira.
   Kalau MU diserang, masjid dan JP tidak ikut tumbang. Ini alasan
   terkuat skema sewa VPS terpisah.
2. Tutup port: hanya SSH (kunci, port khusus) dan web 80/443 yang
   terbuka. one-api, gateway, status bot hanya localhost / dibatasi
   firewall. Catatan: saat ini panel one-api masbot :8080 dan status
   :5000 terbuka publik — untuk server MU jangan diulangi; sekalian
   pertimbangkan menutup/membatasi yang lama.
3. Mini web di belakang Cloudflare (proxy + rate limit + mode
   under-attack bila perlu), IP asal server tidak dipublikasikan.
4. Anti-spam di bot: batas pesan per nomor per menit, antrean proses,
   nomor yang membanjir otomatis diabaikan sementara, AI hanya menjawab
   dalam kuota harian per nomor; menu statis tetap jalan tanpa AI.
5. Token one-api khusus MU dengan batas kuota; key Gemini project MU
   terpisah — serangan menghabiskan kuota MU saja, bukan masjid.
6. Akses developer web dibatasi: sinkron data paket cukup baca
   (API/web publik), tidak ada akses server, database, atau token.
7. Monitoring + alert ke WhatsApp Yang Mulia bila bot disconnect,
   CPU/RAM melonjak, atau trafik tidak wajar; backup database dan
   konfigurasi berkala supaya pemulihan cepat.
8. Kontrak tertulis: nomor dan data milik MU Travel, sistem dikelola
   penyedia; gangguan dari pihak ketiga di luar kendali wajar
   ditangani best-effort dalam maintenance.

Kesimpulan: risiko iseng tidak bisa dihapus, tapi bisa dibuat tidak
mematikan — server terpisah, port tertutup, Cloudflare, anti-spam,
kuota terpisah. Yang paling penting nomor 1 dan 2.
