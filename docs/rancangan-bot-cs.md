# Rancangan Bot CS MU Travel (konsep)

Arahan Yang Mulia, 12 Des 2026:
- PIC belum pasti → sementara eskalasi ke nomor admin creator
- Nomor bot kemungkinan BARU, fungsi eskalasi semacam vira
- Brosur & paket dari https://travelmunyata.com/
- Alur pembayaran & harga jasa: skip dulu
- Fungsi inti: menjawab langsung pertanyaan calon jamaah tentang Umroh dan Haji, sesuai database yang diinput

## Arsitektur (mengikuti konsep 5 Des 2026)
- Wajah vira: CS untuk pelanggan luar, jawab dari data, ketik CS/ADMIN atau mentok → relay ke admin, AI berhenti untuk nomor itu
- Mesin masbot: database persisten, notifikasi admin, state anti-duplikat, halaman status
- Jalur: sesi BARU di gateway2 (multi-user trial), session wajib eksplisit di setiap kirim, tidak mengganggu vira/masbot
- Uji lokal dulu sebelum menyentuh VPS live

## Tabel database usulan
1. `perusahaan` — nama, tagline, izin PPIU/PIHK, alamat, kontak, keunggulan
2. `paket` — lihat paket-aktif.csv (id, nama, tipe, tanggal, durasi, maskapai, bandara, hotel, sisa seat, harga quad/triple/double, status, catatan)
3. `fasilitas` — termasuk / tidak termasuk, per paket atau global
4. `faq` — pertanyaan, jawaban, kata kunci (diisi admin; yang belum ada di web masuk sini setelah PIC menetapkan)
5. `haji` — kosong dulu; bot eskalasi semua pertanyaan haji rinci sampai data diinput
6. `leads` — nomor, nama, paket diminati, waktu, status tindak lanjut (tanpa pembayaran dulu)
7. `eskalasi` — nomor, alasan, waktu, status ditangani admin

## Alur percakapan
1. Salam + menu singkat: 1) Paket Umroh 2) Paket Haji 3) Fasilitas & syarat 4) Hubungi admin
2. Calon jamaah bisa langsung bertanya bebas (tidak wajib menu); bot menjawab dari database
3. Tanya harga/seat → jawab dari tabel paket + penutup "dapat berubah, kami konfirmasikan ke admin"
4. Minat daftar → catat lead, tawarkan diteruskan ke admin
5. Di luar database / nego / komplain / CS → eskalasi admin creator, AI berhenti untuk nomor itu
6. Admin selesai → AI aktif lagi untuk nomor itu

## Contoh jawab
- "Paket Januari dari Surabaya ada?" → Paket 27 Jan 2027, 16 hari, Lion Air dari Juanda, mulai Rp40.179.000 (Quad), sisa seat 12, hotel Tala Jayadi / Hayyah Huda.
- "Haji furoda berapa?" → Belum ada di database: bot menyampaikan akan diteruskan ke admin, tidak menyebut angka.
- "DP berapa?" → Sama: eskalasi, karena web tidak memuat DP/rekening.

## Langkah berikutnya (menunggu arahan)
A. Tetapkan database: Supabase (seperti masjid) atau Google Sheets (mudah diedit PIC)?
B. Nama sesi gateway2, mis. `mutravel`
C. Nomor bot baru + nomor admin creator untuk eskalasi
D. Verifikasi 2 data konflik di basis-data-mu-travel.md
E. Isi FAQ haji/syarat/DP dari PIC
