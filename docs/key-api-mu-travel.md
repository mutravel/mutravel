# Key API Bot CS MU Travel

Pertanyaan Yang Mulia, 12 Des 2026: bot MU enaknya pakai key baru atau
masih nutut key lama masbot/vira?

## Fakta kuota
- Kuota gratis Gemini berlaku PER PROJECT, bukan per key. Key baru di
  project yang sama tidak menambah kuota.
- Flash-Lite dilaporkan ±500 permintaan/hari per project (angka tidak
  diterbitkan resmi Google, bisa berubah).
- Kolam sekarang: 5 akun Gemini + Free Key di one-api, melayani masbot+vira.
- Bot MU hemat AI: menu statis tanpa AI, AI hanya untuk tanya-jawab bebas
  dari database. Perkiraan awal puluhan permintaan/hari.

## Rekomendasi: bertahap
1. Pilot/konsep: pakai kolam key lama lewat one-api — masih sangat nutut,
   tanpa biaya dan tanpa akun baru. Bot MU memakai TOKEN one-api sendiri
   (terpisah dari token masbot/vira) supaya pemakaian tercatat dan bisa
   dicabut tanpa mengganggu bot lain.
2. Produksi untuk MU Travel (klien komersial): buat project/akun Gemini
   KHUSUS MU Travel, 2 key dari 2 project berbeda bila bisa.
   - Channel one-api grup khusus `mutravel` berisi key MU saja
     (tangga 3.1 -> 3.5 -> Hydrogen), token bot MU hanya boleh grup itu.
   - Alasan: kuota MU tidak menggerus kuota masjid (dana umat) dan vira;
     lonjakan musim umroh tidak mematikan masbot; pemakaian/biaya MU
     terukur sendiri; kalau kerja sama berhenti, key/token tinggal dicabut.
3. Jangan campur key MU ke channel masbot/vira dan sebaliknya.

Kesimpulan: nutut pakai lama untuk pilot, key/project baru khusus MU
begitu masuk produksi.
Keputusan Yang Mulia (12 Des 2026): nanti create API key baru dengan
kode projek MU — project Gemini khusus MU Travel (nama/kode proyek MU),
channel one-api grup `mutravel`, token one-api khusus bot MU.
Belum dibuat; dibuat saat masuk tahap produksi/pemasangan bot.
