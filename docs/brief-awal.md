# Proyek CS MU Travel — Brief Awal

Dibuka: 12 Desember 2026
Status: brief awal, detail klien belum masuk

## Konsep dasar (dari arahan Yang Mulia, 5 Des 2026)
- Wajah / layanan pelanggan seperti **vira**: melayani pelanggan luar, menjawab dari data usaha, eskalasi ke admin manusia bila perlu (AI berhenti untuk nomor itu selama admin menangani).
- Fungsi seperti **masbot**: AI dengan tool, database persisten, cron/laporan, broadcast terjadwal, OCR bukti bayar, notifikasi ke pemilik, anti-duplikat/state persisten, halaman status.
- Jalur WhatsApp: **gateway2** (multi-session), sekaligus uji coba multi-user.

## Yang perlu diisi dari MU Travel
1. MU Travel ini travel apa? (umroh/haji, wisata, tiket, rental, dll) — nama lengkap usaha & kota
2. PIC / pemilik: nama + nomor WA admin yang menerima eskalasi & laporan
3. Nomor WA yang akan dipakai bot (nomor baru atau nomor usaha yang sudah jalan?)
4. Data yang harus bisa dijawab bot: paket/jadwal, harga, fasilitas, syarat dokumen, cara daftar, rekening pembayaran
5. Alur pendaftaran: cukup catat lead, atau sampai terima bukti transfer (OCR) + catat ke Sheets/database?
6. Jam layanan & gaya bahasa sapaan
7. Kesepakatan harga: paket Dasar/Plus + perawatan bulanan (patokan lama: Dasar Rp500rb, Plus Rp1jt, perawatan Rp150rb/bln, Plus laporan/OCR Rp250rb/bln — belum tentu yang dipakai untuk MU Travel)

## Usulan tahapan
1. Kumpulkan data usaha (brosur paket, harga, FAQ yang paling sering ditanya)
2. Susun basis pengetahuan + alur eskalasi
3. Pasang sesi baru di gateway2, uji dengan nomor sendiri
4. Uji skenario: tanya paket, tanya harga, daftar, kirim bukti bayar, minta admin
5. Serah terima + panduan admin
