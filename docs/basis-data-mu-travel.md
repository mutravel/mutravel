# MU Travel — Basis Data untuk Bot CS

Sumber: https://travelmunyata.com/ dan halaman /layanan + detail paket
Diambil: 12 Desember 2026, 16.16 WIB
Status: konsep. PIC belum ditetapkan; sementara eskalasi ke nomor admin creator.

## Profil
- Nama: MU Travel Jember
- Tagline: Umrah Nyata (Nyaman - Amanah - Terjangkau)
- Bidang: Umroh & Haji
- Izin: PPIU 91201044207990001, PIHK 91201044207990003
- Alamat: Jl. Hayam Wuruk No 08, Kaliwates, Jember, Jawa Timur 68135
- Kontak di web saat ini: +62 858-6953-6999, info@mu.com
  - Catatan: hasil pencarian lama menampilkan 0895-0827-7499. Bot pakai nomor yang tampil di web saat ini, dan nomor bot sendiri direncanakan nomor BARU.
- Keunggulan yang diklaim web: tim mutawwif berpengalaman, berizin resmi, harga terjangkau, pemesanan mudah 3 langkah <5 menit
- Fasilitas umum: manasik intensif, perlengkapan premium (koper, batik, ihram/mukena, tas paspor), bus AC eksekutif, penerbangan langsung, hotel bintang 5 dekat masjid, katering menu Nusantara 3x sehari
- Ada aplikasi jamaah: info jamaah, keberangkatan, absensi manasik, qiblat

## Paket aktif di web (keberangkatan 2027)
Lihat file `paket-aktif.csv` untuk versi database-nya.

1. Umroh Sya'ban Jakarta 9 Hari (Ruby) — 10 Jan 2027, Saudi Arabian Airlines, Soetta, hotel Makkah Maysan Al Maqam / Madinah Hayyah Golden, sisa 26 seat, Quad Rp36.779.000, Triple Rp38.179.000, Double Rp39.879.000
2. Umroh Keberangkatan Jakarta 9 Hari (Ruby) — daftar web: 12 Jan 2027, Saudi Arabian Airlines, Soetta, Retaj Villa / Golden Tulib Zahabi, sisa 13 seat, Quad Rp37.979.000 (Triple/Double tidak tampil)
   - ⚠️ KONFLIK DATA: halaman detail paket ini menulis tanggal 2026-10-27. Bot TIDAK boleh menjawab tanggal paket ini sebelum diverifikasi admin.
3. Umroh Sya'ban Senggol Ramadhan Surabaya 16 Hari (Arafah) — 27 Jan 2027, Lion Air, Juanda, Tala Jayadi / Hayyah Huda, sisa 12 seat, Quad Rp40.179.000, Triple Rp41.479.000, Double Rp42.979.000
4. Paket Lailatul Qadar + Syawal Aceh 17 Hari (Pahala) — 25 Feb 2027, Air Asia, Sultan Iskandar Muda, Mater Jiwar / Al Saha, sisa 15 seat, Quad Rp44.879.000, Triple Rp50.879.000, Double Rp55.879.000
5. Umroh Lailatul Qadar + Syawal Jakarta 17 Hari (Pahala) — 25 Feb 2027, Air Asia, Soetta, Mater Jiwar / Al Saha, sisa 15 seat, Quad Rp45.979.000, Triple Rp51.979.000, Double Rp56.979.000
6. Umroh Lailatul Qadar + Syawal Surabaya 17 Hari (Pahala) — 25 Feb 2027, Air Asia, Juanda, Mater Jiwar / Al Saha, sisa 14 seat, Quad Rp46.279.000, Double Rp57.279.000
   - ⚠️ Harga Triple di web tertulis Rp52.790.002 (tidak wajar, pola paket lain Triple = Quad + Rp6.000.000). Bot tidak boleh menyebut harga Triple paket ini sebelum diverifikasi.

Paket Sep–Des 2026 di web semuanya SOLD / sisa seat 0 / harga Rp0 — bot tidak menawarkannya.

## Fasilitas termasuk (semua paket aktif, sama)
Tiket PP ekonomi, hotel Makkah & Madinah sesuai program, bus eksekutif AC di Arab Saudi, makan 3x sehari menu Indonesia, visa umrah resmi, air zamzam 5 liter (jika diizinkan otoritas), muthawif berpengalaman, manasik 1x sebelum berangkat, kain ihram/mukena, seragam batik, koper bagasi 24 inch, tas paspor & buku panduan.

## Fasilitas tidak termasuk
Pembuatan paspor baru, vaksin meningitis (jika diwajibkan), pengeluaran pribadi, kelebihan bagasi, kursi roda/muthawif khusus mandiri, tour di luar program, upgrade kamar personal.

## Yang BELUM ada di web (bot harus eskalasi, tidak mengarang)
- Paket Haji: harga, jadwal, jenis (reguler/khusus/furoda), masa tunggu — web hanya menyebut izin PIHK dan "paket Umrah & Haji", tanpa rincian haji
- Syarat dokumen pendaftaran (KTP, KK, paspor, foto, buku nikah, dll)
- DP / cara pembayaran / rekening / cicilan / pelunasan
- Kebijakan pembatalan & refund
- Itinerary harian per paket, jarak hotel ke masjid, jadwal manasik
- Handling dari Jember ke bandara keberangkatan (Jakarta/Surabaya/Aceh)
- Harga anak / bayi, lansia, kursi roda

## Aturan jawab bot (usulan)
1. Jawab HANYA dari database yang diinput. Tidak ada di database = jangan mengarang.
2. Harga & sisa seat selalu ditutup: "Harga dan ketersediaan dapat berubah sewaktu-waktu, akan kami konfirmasikan ke admin."
3. Pertanyaan di luar database, minta daftar, nego harga, komplain, atau ketik CS/ADMIN → eskalasi ke admin creator (sementara), AI berhenti untuk nomor itu seperti pola vira.
4. Sapaan sopan khas jamaah: Assalamualaikum, Bapak/Ibu. Bahasa Indonesia sederhana.
5. Data konflik/typo (ditandai ⚠️ di atas) tidak dijawab sampai admin membetulkan database.
