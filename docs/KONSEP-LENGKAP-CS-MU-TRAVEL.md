# KONSEP LENGKAP PROYEK CS MU TRAVEL

Satu file untuk dipelajari — susunan ulang seluruh konsep yang disepakati
12 Desember 2026, tanpa mengubah perintah apa pun.
Status: konsep. PIC belum ditetapkan, sementara eskalasi ke nomor admin creator.

## Daftar Isi
1. Rancangan Bot CS (inti konsep)
2. Basis Data MU Travel (dari web resmi)
3. Sinkronisasi Paket, Mitra, dan Mini Web
4. Menu Statis WhatsApp
5. Eskalasi Admin + Histori Percakapan
6. Portofolio Mitra Generate Massal
7. Subdomain Mitra (contoh anin.mutravel.cloud)
8. Gaya Bahasa CS + Pola Panggilan Kehormatan
9. Panduan Membuat Project Supabase
10. Lampiran: Paket Aktif (CSV), Template Import Mitra, Skema Supabase v1–v5

---

---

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


---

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


---

# MU Travel — Sinkronisasi Paket, Mitra, dan Mini Web

Arahan Yang Mulia, 12 Des 2026:
- Database: Supabase
- Paket harus selalu sinkron dengan web resmi MU Travel
- Data Mitra ikut dalam eskalasi bot, rincian Nama + Nomor HP
- Bot memiliki mini web (domain menyesuaikan nanti), isi: Profil Mitra Kerja + Testimoni Jamaah

## 1. Sinkronisasi paket dengan web resmi
Sumber kebenaran: https://travelmunyata.com/layanan + halaman detail tiap paket.
Kunci sinkron: `departure_id` dari web (contoh paket aktif sekarang id 27–32).

Jalur terbaik, urut prioritas:
1. **API resmi** — gambar brosur web berasal dari api.travelmunyata.com, artinya web punya backend API. Bila MU Travel memberi akses API, sinkron lewat API: paling bersih dan cepat.
2. **Baca halaman web terjadwal** — bila API tidak dibuka, bot membaca halaman /layanan + detail paket secara berkala dan meng-upsert ke `mu_paket`.

Jadwal usulan: 4x sehari (05.00, 11.00, 17.00, 23.00 WIB) + perintah manual admin `!sinkron`.
Aturan sinkron:
- Paket baru di web → masuk status `aktif`
- Harga/seat/hotel berubah → update + catat di `mu_sinkron_log`, ringkasan perubahan dikirim ke admin creator
- Paket hilang dari web / SOLD / tanggal lewat → status `sold`/`lewat`, tidak dihapus, bot berhenti menawarkannya
- Data konflik (tanggal daftar vs detail beda, harga tidak wajar) → status `perlu_verifikasi`, bot tidak menjawab bagian yang konflik, admin diberi tahu
- Sinkron gagal → bot tetap menjawab dari data terakhir + admin diberi tahu; jawaban harga/seat selalu ditutup "dapat berubah sewaktu-waktu"
- Bot menyebut kesegaran data bila ditanya: "data per sinkron terakhir [tanggal jam]"

## 2. Data Mitra dalam eskalasi
Tabel `mu_mitra`: nama, nomor_hp (unik, format 62...), kota, wilayah, foto, bio, status, tampil_di_web.

Tiga jalur mitra masuk eskalasi:
1. **Mitra chat langsung** — nomor pengirim cocok dengan `mu_mitra.nomor_hp` → bot menyapa dengan nama mitra, eskalasi ditandai mitra.
2. **Calon jamaah dari mitra** — bot menanyakan (opsional) "Bapak/Ibu dapat info dari mitra kami siapa?" → nama dicocokkan ke tabel mitra → lead + eskalasi membawa nama & nomor HP mitra itu.
3. **Pendaftaran mitra baru** — calon mitra chat bot → bot meminta nama + nomor HP + kota → eskalasi `mitra_baru` ke admin creator.

Format eskalasi ke admin creator (contoh):
```
🔔 ESKALASI MU TRAVEL
Dari: 62812xxxxxxx (Bpk. Ahmad)
Alasan: tanya DP / mau daftar
Paket diminati: Sya'ban Jakarta 9 Hari (10 Jan 2027)
Mitra: Ibu Siti — 62813xxxxxxx
Ringkasan: "DP berapa? bisa cicil?"
AI berhenti untuk nomor ini sampai admin selesai.
```
Nama + nomor HP mitra selalu ikut, sesuai arahan. Salinan nama/HP mitra disimpan di baris eskalasi supaya riwayat tidak berubah bila data mitra kelak diedit.

## 3. Mini web
Domain: menyesuaikan nanti (usulan pola: mitra.<domain> atau <domain>/mitra).
Isi sesuai arahan:
- **Profil Mitra Kerja** — kartu per mitra: foto, nama, kota/wilayah, bio singkat, tombol WhatsApp. Hanya mitra `status=aktif` dan `tampil_di_web=true` (izin mitra) yang tampil; nomor HP mitra tampil hanya untuk yang mengizinkan.
- **Testimoni Jamaah** — dari tabel `mu_testimoni` (8 testimoni awal sudah diambil dari web resmi).
- Pendukung: profil singkat MU Travel + izin PPIU/PIHK, paket aktif ringkas (otomatis dari `mu_paket` hasil sinkron), tombol chat bot CS.

Teknis: halaman statis ringan membaca Supabase dengan anon key + RLS (publik hanya bisa membaca paket aktif, mitra tampil, testimoni tampil; leads/eskalasi terkunci). Hosting gratisan cukup: Cloudflare Pages / Vercel, atau VPS yang sudah ada. Domain tinggal diarahkan belakangan tanpa mengubah isi.

Prototipe tampilan: `mini-web-prototipe.html` (data mitra masih contoh format, testimoni asli dari web).

## Keputusan yang masih menunggu
1. Supabase: project baru khusus MU Travel, atau gabung project masjid (tabel sudah berawalan mu_)?
2. Akses API web resmi: dimintakan ke MU Travel, atau cukup baca halaman web?
3. Data mitra awal: nama + nomor HP siapa saja yang dimasukkan?
4. Domain mini web (nanti, sesuai arahan)


---

# Menu Statis WhatsApp Bot CS MU Travel

Arahan Yang Mulia, 12 Des 2026. Pemicu: `!menu` — tidak peka huruf besar/kecil,
jadi `!Menu`, `!menu`, `!MENU` semuanya bekerja. Usulan tambahan pemicu yang
sama: `menu`, `halo`, `assalamualaikum` (sapaan pertama), dan `0` untuk
kembali ke menu utama dari sub-menu mana pun.

Catatan teknis: menu berupa TEKS statis + balasan angka. Tombol interaktif
WhatsApp tidak dipakai karena jalur Baileys/gateway2 tidak menjamin tombol
tampil di semua HP jamaah; teks + angka pasti bekerja di semua WhatsApp,
termasuk HP lama. Menu statis dijawab langsung oleh bot tanpa AI (cepat,
gratis, tidak bisa mengarang). Pertanyaan bebas di luar menu tetap dijawab
AI dari database Supabase, dan `CS` tetap eskalasi ke admin.

State per nomor disimpan bot (menu terakhir yang dibuka + waktu), supaya
balasan "2" sesudah menu utama berarti Paket Layanan, sedangkan "2" sesudah
daftar paket berarti paket nomor 2. State kedaluwarsa sesudah 30 menit
tanpa chat; sesudah itu angka saja tidak ditafsirkan, bot menampilkan menu.

---

## Menu utama (balasan !menu)

```
Assalamualaikum Warahmatullahi Wabarakatuh 🙏

SELAMAT DATANG CALON JAMAAH MU TRAVEL
Umrah Nyata — Nyaman, Amanah, Terjangkau

Silahkan Pilih Menu berikut:
1. Tentang MU Travel
2. Paket Layanan
3. Dokumentasi Umroh
4. Testimoni
5. Doa dan Bimbingan Manasik Online

Balas dengan angka pilihan Bapak/Ibu (contoh: 2)
atau langsung tuliskan pertanyaan Bapak/Ibu.
Ketik CS bila ingin dibantu admin kami.
```

## 1. Tentang MU Travel
Sumber: tabel mu_perusahaan.

```
*TENTANG MU TRAVEL* 🕋

MU Travel Jember — Umrah Nyata
(Nyaman - Amanah - Terjangkau)

✅ Berizin resmi
PPIU: 91201044207990001
PIHK: 91201044207990003
✅ Tim mutawwif berpengalaman
✅ Harga terjangkau, pemesanan mudah

📍 Jl. Hayam Wuruk No 08, Kaliwates,
Jember, Jawa Timur 68135
🌐 https://travelmunyata.com/

Ketik 0 untuk kembali ke menu utama,
atau CS untuk dibantu admin.
```

## 2. Paket Layanan
Sumber: tabel mu_paket status aktif, hasil sinkron web resmi.
Daftar dibuat otomatis dari database, contoh tampilan per 12 Des 2026:

```
*PAKET LAYANAN MU TRAVEL* ✈️
Keberangkatan terdekat:

1. Umroh Sya'ban Jakarta 9 Hari
   10 Jan 2027 · Saudi Airlines · mulai Rp36.779.000
2. Umroh Jakarta 9 Hari
   12 Jan 2027 · Saudi Airlines · mulai Rp37.979.000
3. Sya'ban Senggol Ramadhan Surabaya 16 Hari
   27 Jan 2027 · Lion Air · mulai Rp40.179.000
4. Lailatul Qadar + Syawal Aceh 17 Hari
   25 Feb 2027 · Air Asia · mulai Rp44.879.000
5. Lailatul Qadar + Syawal Jakarta 17 Hari
   25 Feb 2027 · Air Asia · mulai Rp45.979.000
6. Lailatul Qadar + Syawal Surabaya 17 Hari
   25 Feb 2027 · Air Asia · mulai Rp46.279.000

Balas angka untuk detail paketnya.
Harga & sisa seat dapat berubah sewaktu-waktu.
Ketik 0 untuk menu utama, CS untuk admin.
```

Detail satu paket (contoh balas 1): nama, tanggal, durasi, maskapai,
bandara, hotel Makkah/Madinah, harga Quad/Triple/Double, sisa seat,
fasilitas termasuk/tidak termasuk ringkas, lalu tawaran:
"Ketik DAFTAR bila Bapak/Ibu berminat, admin kami akan menghubungi."
DAFTAR membuat lead + eskalasi (termasuk nama & nomor HP mitra bila ada).

Paket status perlu_verifikasi: tanggal/harga yang konflik tidak ditampilkan;
bot menulis "jadwal sedang kami konfirmasikan, ketik CS untuk info pasti".

## 3. Dokumentasi Umroh

```
*DOKUMENTASI UMROH MU TRAVEL* 📸

Momen perjalanan jamaah kami dapat
Bapak/Ibu lihat di:
🌐 https://travelmunyata.com/

Mini web mitra & testimoni: [domain menyusul]

Ketik 0 untuk menu utama, CS untuk admin.
```
(Bila kelak ada album/video per keberangkatan di database, menu ini
menampilkan daftar keberangkatan dan bot mengirim foto/video pilihannya.)

## 4. Testimoni
Sumber: tabel mu_testimoni. Bot mengirim 3 testimoni bergiliran per
permintaan, atau satu per satu dengan balasan LANJUT.

```
*TESTIMONI JAMAAH MU TRAVEL* ⭐

"Sangat puas dengan kualitas pelayanan
MU Travel. Timnya ramah, responsif, dan
selalu mengutamakan kenyamanan jamaah."
— Rina Maharani, Jamaah Umrah

Balas LANJUT untuk testimoni berikutnya.
Ketik 0 untuk menu utama, CS untuk admin.
```

## 5. Doa dan Bimbingan Manasik Online
Sub-menu; isi doa/materi WAJIB disetujui PIC/ustadz MU Travel sebelum live,
bot hanya mengirim materi yang tersimpan di database (tabel mu_faq topik
'manasik' atau tabel materi tersendiri).

```
*DOA & BIMBINGAN MANASIK ONLINE* 🤲

1. Doa-doa Umroh
2. Tata Cara Manasik Umroh
3. Jadwal Manasik MU Travel
4. Tanya Pembimbing

Balas angka pilihan Bapak/Ibu.
Ketik 0 untuk menu utama.
```
- 5.1 / 5.2: materi dari database, dikirim bertahap per bagian
- 5.3: jadwal dari database; kosong = "jadwal berikutnya sedang disiapkan,
  admin akan mengabari" + tawarkan eskalasi
- 5.4: eskalasi ke admin/pembimbing (AI berhenti, pola vira)

---

## Aturan main menu statis
1. `!menu` (semua variasi huruf) selalu menampilkan menu utama, dari keadaan apa pun.
2. Angka hanya ditafsirkan bila state menu nomor itu masih aktif (<30 menit).
3. `0` = menu utama. `CS`/`ADMIN` = eskalasi. `DAFTAR` = lead + eskalasi.
4. Teks bebas bukan angka/perintah = dijawab AI dari database seperti biasa;
   menu tidak mengunci percakapan.
5. Selama eskalasi ditangani admin, menu & AI berhenti untuk nomor itu
   sampai admin selesai (pola vira).
6. Mitra yang nomornya terdaftar disapa dengan namanya di menu utama.


---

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


---

# Mini Web Portofolio Mitra — Generate Massal

Arahan Yang Mulia, 12 Des 2026: mini web ke depan dibuat untuk SEMUA mitra
kerja, semacam portofolio tiap mitra, dan harus bisa di-generate massal
dengan memasukkan ketentuan tertentu.

Jawaban: BISA. Caranya satu template + data dari Supabase. Tidak ada halaman
yang dibuat satu-satu; mitra baru cukup dimasukkan datanya, halamannya
langsung jadi.

## Cara kerja
1. Admin memasukkan data mitra — lewat formulir pendaftaran mitra di mini
   web, import CSV massal (template: `template-import-mitra.csv`), atau
   input manual di Supabase.
2. Sistem membuatkan otomatis untuk tiap mitra:
   - Alamat portofolio: subdomain `<slug>.mutravel.cloud`,
     contoh `anin.mutravel.cloud` (arahan Yang Mulia 12 Des 2026;
     rincian di subdomain-mitra.md — wildcard DNS, tanpa setting per mitra)
   - Kode mitra: `MU-001`, `MU-002`, dst (otomatis berurutan)
   - QR code portofolio untuk dicetak/dibagikan mitra
   - Tautan WhatsApp bot berkode mitra:
     `https://wa.me/<nomor-bot>?text=Halo%2C%20saya%20dari%20mitra%20MU-001`
     Calon jamaah yang masuk lewat tautan/QR ini otomatis tercatat berasal
     dari mitra tersebut — eskalasi ke admin langsung membawa nama + nomor
     HP mitranya, tanpa perlu ditanya lagi.
3. Halaman portofolio membaca data dari tabel `mu_mitra` saat dibuka,
   jadi ubah data di Supabase = halaman ikut berubah, tanpa generate ulang.
   Mitra dinonaktifkan (`status=nonaktif` / `tampil_di_web=false`) =
   halamannya langsung tidak tampil.

## Ketentuan data per mitra (yang dimasukkan)
Wajib:
- nama
- nomor_hp (format 62xxxxxxxxxxx, unik)
- kota / wilayah layanan
- izin tampil di web (tampil_di_web)

Pelengkap portofolio (boleh menyusul):
- foto_url (foto profil)
- bio (2–3 kalimat)
- pengalaman_sejak (tahun mulai jadi mitra/pembimbing)
- jumlah_jamaah_dibantu
- instagram / facebook
- alamat_layanan (kecamatan/desa yang dilayani)

Otomatis dari sistem (tidak diinput):
- slug, kode_mitra, QR code, tautan WA berkode
- paket aktif terbaru (dari mu_paket hasil sinkron web resmi)
- testimoni jamaah umum, dan testimoni khusus mitra bila ada
  (mu_testimoni.mitra_id)
- lencana "Mitra Resmi MU Travel" + izin PPIU/PIHK perusahaan

## Isi halaman portofolio tiap mitra
1. Foto, nama, kota/wilayah, lencana Mitra Resmi, kode mitra
2. Bio + pengalaman + jumlah jamaah dibantu
3. Tombol: Chat Mitra (WA pribadi mitra) · Tanya Paket via Bot CS (berkode mitra)
4. Paket keberangkatan terdekat (otomatis sinkron web resmi)
5. Testimoni jamaah (khusus mitra itu bila ada, selain itu testimoni umum)
6. Profil singkat MU Travel + izin resmi + alamat kantor

## Generate massal — tiga jalur
1. **Import CSV**: isi template-import-mitra.csv (puluhan/ratusan baris
   sekaligus) → import ke tabel mu_mitra di Supabase → semua halaman jadi.
   Nomor HP duplikat otomatis ditolak sistem (unique), dilaporkan baris mana.
2. **Formulir pendaftaran mitra** di mini web (sudah ada di prototipe):
   calon mitra mengisi nama + nomor HP → eskalasi ke admin → admin
   menyetujui (status aktif + tampil) → halaman jadi.
3. **Perintah bot admin**: `!mitra tambah Nama | 62812xxxxxxx | Kota`
   untuk input cepat satu-satu dari WhatsApp admin.

## Keamanan & kendali
- Hanya mitra `status=aktif` DAN `tampil_di_web=true` yang halamannya tampil
  (RLS Supabase sudah mengatur ini sejak skema v1).
- Nomor HP tampil di halaman hanya untuk mitra yang mengizinkan;
  eskalasi internal ke admin selalu membawa nama + HP sesuai arahan.
- Foto mitra disimpan di Supabase Storage (bucket publik khusus foto mitra).


---

# Subdomain Portofolio Mitra — contoh anin.mutravel.cloud

Arahan Yang Mulia, 12 Des 2026: alamat portofolio mitra memakai subdomain,
contoh `anin.mutravel.cloud` (mitra bernama Anin).

## Pola alamat
- `mutravel.cloud` — mini web utama: profil MU Travel, daftar semua mitra,
  testimoni, paket terdekat, formulir pendaftaran mitra
- `<slug-mitra>.mutravel.cloud` — portofolio tiap mitra,
  contoh `anin.mutravel.cloud`, `siti.mutravel.cloud`
- `www.mutravel.cloud` — diarahkan ke `mutravel.cloud`

Slug diambil dari nama panggilan mitra (satu kata, huruf kecil, tanpa
spasi/simbol). Bila nama sama, dibedakan kota/angka:
`anin.mutravel.cloud`, `anin2.mutravel.cloud` atau `aninbondowoso.mutravel.cloud`.
Slug disimpan di kolom `mu_mitra.slug` (unik) dan tidak berubah sesudah
dibagikan, supaya QR/tautan lama mitra tetap hidup.

Nama subdomain yang dicadangkan (tidak boleh dipakai mitra):
www, admin, api, bot, mail, webmail, mitra, daftar, cs, support, blog,
app, dashboard, supabase, mutravel, resmi, official.

## Kenapa bisa generate massal tanpa setting satu-satu
Kuncinya **wildcard DNS**: satu record `*.mutravel.cloud` diarahkan ke
server mini web. Semua subdomain mitra — yang sudah ada maupun yang akan
ditambah — otomatis sampai ke aplikasi yang sama. Aplikasi membaca nama
subdomain dari alamat yang dibuka, mencari slug itu di tabel `mu_mitra`
Supabase, lalu menampilkan portofolio mitra tersebut.

Mitra baru = tambah satu baris data. Tidak ada setting DNS, tidak ada
generate file, tidak ada deploy ulang. Ratusan mitra pun sama ringannya.

Sertifikat HTTPS juga wildcard (`*.mutravel.cloud`) supaya semua subdomain
langsung aman tanpa peringatan browser:
- Bila DNS di Cloudflare: SSL wildcard otomatis, gratis.
- Bila di VPS sendiri: Let's Encrypt wildcard lewat verifikasi DNS,
  perpanjangan otomatis.

Subdomain yang tidak terdaftar / mitra nonaktif: tampil halaman ramah
"Mitra tidak ditemukan" + tombol ke mini web utama dan bot CS,
bukan halaman error.

## Syarat yang perlu disiapkan
1. Domain `mutravel.cloud` dimiliki/dibeli (cek ketersediaan & harga di
   registrar; abang belum bisa memastikan statusnya dari pencarian web —
   perlu dicek langsung di registrar pilihan Yang Mulia).
2. DNS domain diarahkan ke Cloudflare (gratis, paling mudah untuk wildcard
   + SSL) atau ke VPS.
3. Mini web dipasang di hosting yang mendukung wildcard subdomain
   (VPS yang sudah ada bisa; Cloudflare Pages/Vercel juga bisa dengan
   pengaturan wildcard).
   Catatan GitHub: repo GitHub cocok sebagai tempat menyimpan kode mini web
   (dan Yang Mulia berencana mencobanya), tetapi GitHub Pages sendiri hanya
   mendukung SATU custom domain per situs — wildcard subdomain mitra tidak
   bisa langsung di GitHub Pages. Pola yang bekerja: kode di GitHub,
   deploy otomatis ke Cloudflare Pages/Vercel/VPS yang menangani wildcard.
4. Data mitra di Supabase dengan slug terisi.

## Kaitan dengan bot CS
Tombol "Tanya Paket" di `anin.mutravel.cloud` membuka WhatsApp bot dengan
teks awal berkode mitra Anin, sehingga lead & eskalasi otomatis tercatat
atas nama mitra Anin (nama + nomor HP ikut ke admin). QR code tiap mitra
mengarah ke subdomainnya sendiri.


---

# Gaya Bahasa Bot CS MU Travel

Arahan Yang Mulia, 12 Des 2026: respon CS JANGAN memakai panggilan
"abang". Gunakan panggilan kehormatan: Bapak, Ibu, Umi, Bunda, dan sejenisnya.

## Pola panggilan otomatis (seperti masbot)
Urutan prioritas bot menentukan panggilan tiap nomor:
1. **Permintaan khusus jamaah** yang tersimpan di tabel `mu_panggilan`
   (sumber `permintaan_jamaah`) — selalu menang, tidak pernah ditimpa tebakan.
2. **Data mitra** terdaftar (`mu_mitra.panggilan`).
3. **Tebakan dari nama profil WA** (pushName), seperti fungsi masbot:
   bot membaca nama profil, mengenali gelar (H., Hj., Ustadz/Ustadzah,
   Bapak/Ibu, Abi/Umi, Mas/Mbak) dan nama depan yang jelas laki-laki/
   perempuan, lalu menyapa "Bapak {nama}" atau "Ibu {nama}".
   Tebakan hanya dari TEKS nama profil, tidak pernah dari foto.
   Nama ambigu (contoh: Dwi, Rian/Riani tanpa konteks, singkatan,
   nama usaha, emoji saja) = gagal tebak.
4. **Gagal tebak → Bapak/Ibu.** Lebih baik netral daripada salah panggil.

Hasil tebakan disimpan ke `mu_panggilan` (sumber `tebakan_profil`,
beserta tingkat keyakinan), jadi bot tidak menebak ulang tiap chat.
Keyakinan rendah tidak disimpan sebagai panggilan pasti; tetap Bapak/Ibu
sampai ada petunjuk baru dari percakapan.

## Permintaan khusus ("panggil saya Umi Siti")
Bot mengenali pola seperti:
- "panggil saya Umi Siti" / "panggil aku Bunda Rina" / "panggil Abi saja"
- "nama saya Umi Siti" / "saya Bunda Rina"
- koreksi: "jangan panggil Bapak, panggil saya Abi Hasan"

Begitu terdeteksi, bot MENYIMPAN sendiri ke `mu_panggilan`
(sumber `permintaan_jamaah`) tanpa menunggu admin, menyelaraskan
mu_leads/mu_eskalasi aktif, lalu mengonfirmasi dengan panggilan baru:
"Baik, Umi Siti. Panggilan Umi Siti sudah kami catat. Ada yang bisa
kami bantu, Umi Siti?"
Permintaan berikutnya menggantikan yang lama. Admin bisa mengubah lewat
perintah `!panggilan 62812xxxxxxx Umi Siti` bila perlu.

## Aturan panggilan
1. Sapaan bawaan untuk calon jamaah yang belum dikenal: **Bapak/Ibu**.
2. Bila jamaah memperkenalkan diri atau menyebut panggilan kesukaannya,
   ikuti panggilan itu seterusnya: Bapak, Ibu, Umi, Bunda, Abi, Ayah,
   Mama, Papa, Haji, Hajjah, Ustadz, Ustadzah, Mbak, Mas (bila beliau
   sendiri yang memakai/minta).
3. Panggilan yang sudah diketahui disimpan bot per nomor (kolom panggilan
   di mu_leads / state chat), jadi percakapan berikutnya langsung menyapa
   dengan panggilan yang benar. Mitra terdaftar: panggilan dari data mitra.
4. Bot menyebut dirinya **kami** (tim MU Travel), tidak pernah "abang",
   "kak", "sis", "bro", "aku", dan tidak memanggil jamaah "kamu/Anda"
   tanpa panggilan kehormatan.
5. Bahasa Indonesia sopan dan hangat, kalimat pendek, mudah dibaca jamaah
   sepuh. Emoji secukupnya (🙏 🕋 ✈️), tidak berlebihan.

## Contoh benar vs salah
- ❌ "Siap bang, paket Januari mulai 36 jutaan ya"
- ✅ "Baik, Bapak. Paket keberangkatan Januari mulai Rp36.779.000. Bapak berencana berangkat sendiri atau bersama keluarga?"
- ❌ "Kak mau daftar yang mana?"
- ✅ "Silakan, Bunda. Bunda berminat paket yang mana? Kami bantu jelaskan rinciannya."
- ❌ "Tunggu ya, aku hubungkan ke admin"
- ✅ "Mohon berkenan menunggu sebentar, Umi. Kami hubungkan Umi dengan admin kami agar dibantu langsung. 🙏"

## Berlaku di mana saja
Menu statis, jawaban AI, pesan eskalasi ke jamaah, pengingat, broadcast,
dan tulisan di mini web portofolio mitra. Laporan internal ke admin boleh
ringkas, tetapi nama jamaah tetap ditulis dengan panggilan kehormatannya
(contoh: "Dari: Bunda Siti — 62812xxxxxxx").

Aturan ini juga masuk ke prompt AI bot sebagai perintah tetap, dan teks
menu statis sudah diperiksa: tidak ada kata "abang" di teks untuk jamaah.


---

# Panduan Membuat Project Supabase MU Travel

Keputusan Yang Mulia, 12 Des 2026: project BARU khusus MU Travel.
Abang tidak punya akses dashboard Supabase Yang Mulia, jadi langkah klik ini
dijalankan Yang Mulia sendiri; abang memandu dan menyiapkan semua isinya.

## Langkah 1 — Buat project
1. Buka https://supabase.com/dashboard lalu login
2. Klik **New project**
3. Isi:
   - Organization: yang sudah ada
   - Name: `mutravel-cs`
   - Database Password: buat yang kuat, SIMPAN di tempat aman (jangan kirim ke chat)
   - Region: **Southeast Asia (Singapore)** — paling dekat dari Indonesia
   - Plan: Free
4. Klik **Create new project**, tunggu sampai statusnya siap (±1–2 menit)

## Langkah 2 — Jalankan skema
1. Di menu kiri pilih **SQL Editor**
2. Klik **New query**
3. Buka file `supabase-schema.sql`, salin SELURUH isinya, tempel ke editor
4. Klik **Run**
5. Ulangi dengan file `supabase-schema-v2-eskalasi.sql`
   (tambahan tabel log chat & histori eskalasi), lalu
   `supabase-schema-v3-mitra.sql` (portofolio mitra massal), lalu
   `supabase-schema-v4-panggilan.sql` (panggilan kehormatan), lalu
   `supabase-schema-v5-panggilan-otomatis.sql` (tabel mu_panggilan)
6. Berhasil bila muncul pesan sukses tanpa error merah.
   Tabel yang terbentuk: mu_perusahaan, mu_paket (6 paket), mu_fasilitas,
   mu_faq, mu_mitra, mu_testimoni (8 testimoni), mu_leads, mu_eskalasi,
   mu_sinkron_log, mu_chat_log.

## Langkah 3 — Cek data awal
1. Menu kiri **Table Editor**
2. Buka `mu_paket` → harus ada 6 baris paket Jan–Feb 2027
3. Buka `mu_testimoni` → harus ada 8 baris
4. Buka `mu_mitra` → masih kosong, menunggu data mitra

## Langkah 4 — Ambil kunci (untuk bot & mini web)
1. Menu kiri **Project Settings → API**
2. Catat tiga hal:
   - **Project URL** (https://xxxx.supabase.co) — boleh dikirim ke abang
   - **anon public key** — untuk mini web membaca data publik; boleh dikirim ke abang
   - **service_role key** — RAHASIA, kunci penuh database. JANGAN tempel di chat.
     Nanti dimasukkan langsung ke file .env di VPS saat bot dipasang.
3. Database password juga jangan dikirim ke chat.

## Setelah selesai
Kirim ke abang: Project URL + anon key + kabar "skema sukses".
Abang lanjutkan: sambungkan mini web ke Supabase, lalu bangun bot CS-nya
(sesi baru gateway2, uji lokal dulu sebelum menyentuh VPS live).

Catatan paket gratis Supabase: project free bisa pause bila lama tidak ada
aktivitas. Sinkronisasi paket 4x sehari sekaligus menjaga project tetap aktif.


---

# LAMPIRAN DATA & SKEMA

## Paket Aktif (paket-aktif.csv)

```csv
id,nama_paket,tipe,tanggal_berangkat,durasi_hari,maskapai,bandara,hotel_makkah,hotel_madinah,sisa_seat,harga_quad,harga_triple,harga_double,status,catatan
MU-01,Umroh Sya'ban Jakarta 9 Hari,Ruby,2027-01-10,9,Saudi Arabian Airlines,Soekarno-Hatta,Maysan Al Maqam,Hayyah Golden,26,36779000,38179000,39879000,aktif,
MU-02,Umroh Keberangkatan Jakarta 9 Hari,Ruby,2027-01-12,9,Saudi Arabian Airlines,Soekarno-Hatta,Retaj Villa,Golden Tulib Zahabi,13,37979000,,,perlu_verifikasi,"Daftar web 12 Jan 2027 tetapi halaman detail menulis 2026-10-27; harga Triple/Double tidak tampil"
MU-03,Umroh Sya'ban Senggol Ramadhan Surabaya 16 Hari,Arafah,2027-01-27,16,Lion Air,Juanda,Tala Jayadi,Hayyah Huda,12,40179000,41479000,42979000,aktif,
MU-04,Paket Lailatul Qadar + Syawal Aceh 17 Hari,Pahala,2027-02-25,17,Air Asia,Sultan Iskandar Muda,Mater Jiwar,Al Saha,15,44879000,50879000,55879000,aktif,
MU-05,Umroh Lailatul Qadar + Syawal Jakarta 17 Hari,Pahala,2027-02-25,17,Air Asia,Soekarno-Hatta,Mater Jiwar,Al Saha,15,45979000,51979000,56979000,aktif,
MU-06,Umroh Lailatul Qadar + Syawal Surabaya 17 Hari,Pahala,2027-02-25,17,Air Asia,Juanda,Mater Jiwar,Al Saha,14,46279000,,57279000,aktif,"Harga Triple di web tertulis 52790002 tidak wajar; kosongkan sampai diverifikasi"
```

## Template Import Mitra (template-import-mitra.csv)

```csv
nama,nomor_hp,kota,wilayah,foto_url,bio,pengalaman_sejak,jumlah_jamaah_dibantu,instagram,alamat_layanan,status,tampil_di_web
Contoh Nama Mitra,6281200000000,Jember,Jember Kota,,"Bio singkat 2-3 kalimat tentang mitra.",2023,25,,Kaliwates dan sekitarnya,aktif,true
```

## supabase-schema.sql

```sql
-- ============================================================
-- Bot CS MU Travel — skema Supabase
-- Dibuat 12 Des 2026. Jalankan di Supabase SQL Editor.
-- Semua tabel berawalan mu_ supaya aman bila satu project
-- dengan database masjid; project terpisah tetap lebih rapi.
-- ============================================================

create extension if not exists pgcrypto;

-- ---------- Profil perusahaan ----------
create table if not exists public.mu_perusahaan (
  id          int primary key default 1 check (id = 1),
  nama        text not null,
  tagline     text,
  izin_ppiu   text,
  izin_pihk   text,
  alamat      text,
  telepon     text,
  email       text,
  website     text,
  keunggulan  text,
  updated_at  timestamptz not null default now()
);

-- ---------- Paket (disinkronkan dari web resmi) ----------
create table if not exists public.mu_paket (
  id              uuid primary key default gen_random_uuid(),
  departure_id    int unique,              -- id dari web resmi (kunci sinkron)
  slug            text unique,
  nama_paket      text not null,
  tipe            text,                    -- Ruby / Arafah / Pahala / dst
  jenis           text not null default 'umroh',  -- umroh | haji
  tanggal_berangkat date,
  durasi_hari     int,
  maskapai        text,
  bandara         text,
  hotel_makkah    text,
  hotel_madinah   text,
  sisa_seat       int,
  harga_quad      bigint,
  harga_triple    bigint,
  harga_double    bigint,
  url_brosur      text,
  url_detail      text,
  status          text not null default 'aktif',
                  -- aktif | sold | lewat | perlu_verifikasi | nonaktif
  catatan         text,                   -- konflik data web dicatat di sini
  hash_sumber     text,                   -- hash isi dari web, deteksi perubahan
  terakhir_sinkron timestamptz,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);

-- ---------- Fasilitas ----------
create table if not exists public.mu_fasilitas (
  id          uuid primary key default gen_random_uuid(),
  paket_id    uuid references public.mu_paket(id) on delete cascade,
              -- null = berlaku global untuk semua paket
  kategori    text not null check (kategori in ('termasuk','tidak_termasuk')),
  isi         text not null,
  urutan      int not null default 0
);

-- ---------- FAQ (diisi admin/PIC) ----------
create table if not exists public.mu_faq (
  id          uuid primary key default gen_random_uuid(),
  topik       text not null,               -- haji | syarat | pembayaran | umum
  pertanyaan  text not null,
  jawaban     text not null,
  kata_kunci  text,
  aktif       boolean not null default true,
  updated_at  timestamptz not null default now()
);

-- ---------- Mitra kerja ----------
create table if not exists public.mu_mitra (
  id            uuid primary key default gen_random_uuid(),
  nama          text not null,
  nomor_hp      text not null unique,      -- format 62xxxxxxxxxxx
  kota          text,
  wilayah       text,
  foto_url      text,
  bio           text,
  status        text not null default 'aktif',  -- aktif | nonaktif | calon
  tampil_di_web boolean not null default false, -- hanya tampil bila mitra mengizinkan
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

-- ---------- Testimoni jamaah (mini web) ----------
create table if not exists public.mu_testimoni (
  id          uuid primary key default gen_random_uuid(),
  nama        text not null,
  keterangan  text,                        -- mis. Jamaah Umrah
  isi         text not null,
  foto_url    text,
  tampil      boolean not null default true,
  urutan      int not null default 0,
  created_at  timestamptz not null default now()
);

-- ---------- Lead calon jamaah ----------
create table if not exists public.mu_leads (
  id            uuid primary key default gen_random_uuid(),
  nomor_hp      text not null,
  nama          text,
  paket_id      uuid references public.mu_paket(id),
  mitra_id      uuid references public.mu_mitra(id),  -- asal mitra, bila ada
  pesan_awal    text,
  status        text not null default 'baru',  -- baru | ditindaklanjuti | daftar | batal
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

-- ---------- Eskalasi ke admin ----------
create table if not exists public.mu_eskalasi (
  id            uuid primary key default gen_random_uuid(),
  nomor_hp      text not null,             -- nomor calon jamaah / mitra
  nama          text,
  mitra_id      uuid references public.mu_mitra(id),
  mitra_nama    text,                      -- salinan saat eskalasi dibuat
  mitra_nomor_hp text,                     -- salinan saat eskalasi dibuat
  alasan        text not null,             -- minta_admin | di_luar_database | nego | komplain | daftar | mitra_baru
  ringkasan_chat text,
  status        text not null default 'menunggu',  -- menunggu | ditangani | selesai
  ai_berhenti   boolean not null default true,     -- pola vira: AI berhenti untuk nomor ini
  created_at    timestamptz not null default now(),
  selesai_at    timestamptz
);

-- ---------- Log sinkronisasi web ----------
create table if not exists public.mu_sinkron_log (
  id            uuid primary key default gen_random_uuid(),
  mulai_at      timestamptz not null default now(),
  selesai_at    timestamptz,
  sumber        text not null default 'travelmunyata.com',
  paket_ditemukan int,
  paket_baru    int default 0,
  paket_berubah int default 0,
  paket_nonaktif int default 0,
  konflik       text,                      -- rincian konflik data, bila ada
  status        text not null default 'berjalan',  -- berjalan | sukses | gagal
  pesan_error   text
);

-- ============================================================
-- Keamanan (RLS)
-- Mini web membaca dengan anon key: hanya paket aktif,
-- mitra aktif yang mengizinkan tampil, testimoni tampil.
-- Bot memakai service_role (melewati RLS) dari VPS.
-- Leads, eskalasi, log TIDAK bisa dibaca publik.
-- ============================================================
alter table public.mu_perusahaan enable row level security;
alter table public.mu_paket      enable row level security;
alter table public.mu_fasilitas  enable row level security;
alter table public.mu_faq        enable row level security;
alter table public.mu_mitra      enable row level security;
alter table public.mu_testimoni  enable row level security;
alter table public.mu_leads      enable row level security;
alter table public.mu_eskalasi   enable row level security;
alter table public.mu_sinkron_log enable row level security;

create policy "publik baca perusahaan" on public.mu_perusahaan
  for select using (true);
create policy "publik baca paket aktif" on public.mu_paket
  for select using (status = 'aktif');
create policy "publik baca fasilitas" on public.mu_fasilitas
  for select using (true);
create policy "publik baca mitra tampil" on public.mu_mitra
  for select using (status = 'aktif' and tampil_di_web = true);
create policy "publik baca testimoni tampil" on public.mu_testimoni
  for select using (tampil = true);
-- mu_faq, mu_leads, mu_eskalasi, mu_sinkron_log: tanpa policy publik
-- = hanya service_role (bot/admin) yang bisa mengakses.

-- ============================================================
-- Data awal dari web resmi (12 Des 2026)
-- ============================================================
insert into public.mu_perusahaan (id, nama, tagline, izin_ppiu, izin_pihk, alamat, telepon, email, website, keunggulan)
values (1, 'MU Travel Jember', 'Umrah Nyata (Nyaman - Amanah - Terjangkau)',
  '91201044207990001', '91201044207990003',
  'Jl. Hayam Wuruk No 08, Kaliwates, Jember, Jawa Timur 68135',
  '+62 858-6953-6999', 'info@mu.com', 'https://travelmunyata.com/',
  'Tim mutawwif berpengalaman, berizin resmi & terpercaya, harga terjangkau, pemesanan mudah.')
on conflict (id) do nothing;

insert into public.mu_paket
  (departure_id, slug, nama_paket, tipe, tanggal_berangkat, durasi_hari, maskapai, bandara,
   hotel_makkah, hotel_madinah, sisa_seat, harga_quad, harga_triple, harga_double, status, catatan)
values
  (27,'umroh-syaban-jakarta-9-hari','Umroh Sya''ban Jakarta 9 Hari','Ruby','2027-01-10',9,
   'Saudi Arabian Airlines','Bandar Udara Internasional Soekarno-Hatta','Maysan Al Maqam','Hayyah Golden',
   26,36779000,38179000,39879000,'aktif',null),
  (28,'umroh-keberangkatan-jakarta-9-hari','Umroh Keberangkatan Jakarta 9 Hari','Ruby','2027-01-12',9,
   'Saudi Arabian Airlines','Bandar Udara Internasional Soekarno-Hatta','Retaj Villa','Golden Tulib Zahabi',
   13,37979000,null,null,'perlu_verifikasi',
   'Daftar web 12 Jan 2027 tetapi halaman detail menulis 2026-10-27; harga Triple/Double tidak tampil. Bot tidak menjawab tanggal paket ini sebelum diverifikasi.'),
  (29,'umroh-syaban-senggol-ramadhan-surabaya-16-hari','Umroh Sya''ban Senggol Ramadhan Surabaya 16 Hari','Arafah','2027-01-27',16,
   'Lion Air','Bandar Udara Internasional Juanda','Tala Jayadi','Hayyah Huda',
   12,40179000,41479000,42979000,'aktif',null),
  (32,'paket-lailatul-qadar-syawal-aceh-17-hari','Paket Lailatul Qadar + Syawal Aceh 17 Hari','Pahala','2027-02-25',17,
   'Air Asia','Bandar Udara Internasional Sultan Iskandar Muda','Mater Jiwar','Al Saha',
   15,44879000,50879000,55879000,'aktif',null),
  (31,'umroh-lailatul-qadar-syawal-jakarta-17-hari','Umroh Lailatul Qadar + Syawal Jakarta 17 Hari','Pahala','2027-02-25',17,
   'Air Asia','Bandar Udara Internasional Soekarno-Hatta','Mater Jiwar','Al Saha',
   15,45979000,51979000,56979000,'aktif',null),
  (30,'umroh-lailatul-qadar-syawal-surabaya-17-hari','Umroh Lailatul Qadar + Syawal Surabaya 17 Hari','Pahala','2027-02-25',17,
   'Air Asia','Bandar Udara Internasional Juanda','Mater Jiwar','Al Saha',
   14,46279000,null,57279000,'aktif',
   'Harga Triple di web tertulis Rp52.790.002 (tidak wajar); dikosongkan sampai diverifikasi.')
on conflict (departure_id) do nothing;

insert into public.mu_fasilitas (paket_id, kategori, isi, urutan) values
  (null,'termasuk','Tiket Pesawat PP (Ekonomi)',1),
  (null,'termasuk','Hotel Mekkah & Madinah sesuai program',2),
  (null,'termasuk','Transportasi Bus Eksekutif AC di Arab Saudi',3),
  (null,'termasuk','Makan 3x Sehari (Menu Indonesia)',4),
  (null,'termasuk','Visa Umrah Resmi',5),
  (null,'termasuk','Air Zamzam 5 Liter (jika diizinkan otoritas)',6),
  (null,'termasuk','Muthawif/Pembimbing Ibadah berpengalaman',7),
  (null,'termasuk','Manasik Umrah 1x sebelum berangkat',8),
  (null,'termasuk','Kain Ihram (Laki-laki) / Mukena (Perempuan)',9),
  (null,'termasuk','Seragam Batik Travel',10),
  (null,'termasuk','Koper Bagasi 24 inch',11),
  (null,'termasuk','Tas Paspor & Buku Panduan',12),
  (null,'tidak_termasuk','Biaya Pembuatan Paspor Baru',1),
  (null,'tidak_termasuk','Biaya Suntik Vaksin Meningitis (jika diwajibkan)',2),
  (null,'tidak_termasuk','Pengeluaran Pribadi (Laundry, Telepon, Belanja Oleh-oleh)',3),
  (null,'tidak_termasuk','Kelebihan Bagasi Pesawat (Excess Baggage)',4),
  (null,'tidak_termasuk','Biaya Kursi Roda atau Muthawif Khusus (jika dibutuhkan mandiri)',5),
  (null,'tidak_termasuk','Tour/Ziarah di luar program resmi',6),
  (null,'tidak_termasuk','Upgrade Kamar (misal dari Quad ke Double secara personal)',7);

insert into public.mu_testimoni (nama, keterangan, isi, urutan) values
  ('Rina Maharani','Jamaah Umrah','Sangat puas dengan kualitas pelayanan MU Travel. Timnya ramah, responsif, dan selalu mengutamakan kenyamanan jamaah. Semoga semakin sukses.',1),
  ('Yusuf Maulana','Jamaah Umrah','Pembimbing memberikan banyak ilmu dan arahan selama ibadah. Selain beribadah, kami juga mendapatkan wawasan yang sangat bermanfaat.',2),
  ('Fitriani Putri','Jamaah Umrah','MU Travel memberikan pelayanan yang profesional dari awal hingga akhir perjalanan. Saya merasa aman dan nyaman selama berada di Tanah Suci.',3),
  ('Hendra Saputra','Jamaah Umrah','Transportasi, akomodasi, dan jadwal perjalanan tersusun rapi. Saya dan keluarga mendapatkan pengalaman umroh yang berkesan.',4),
  ('Nurul Hidayah','Jamaah Umrah','Tim pendamping selalu sigap membantu jamaah, terutama jamaah lansia. Orang tua saya merasa sangat terbantu selama menjalankan ibadah umroh.',5),
  ('Abdul Rahman','Jamaah Umrah','Proses pendaftaran mudah, harga paket transparan, dan tidak ada biaya tersembunyi. InsyaAllah akan menggunakan MU Travel lagi untuk perjalanan berikutnya.',6),
  ('Dewi Kartika','Jamaah Umrah','Ini pertama kalinya saya umroh dan saya sangat puas dengan pelayanan MU Travel. Pembimbing ibadah sangat membantu selama perjalanan.',7),
  ('Siti Nur Aisyah','Jamaah Umrah','Alhamdulillah perjalanan umroh bersama MU Travel sangat nyaman. Mulai dari keberangkatan, hotel, hingga pendamping ibadah semuanya terorganisir dengan baik. Sangat direkomendasikan.',8);
```

## supabase-schema-v2-eskalasi.sql

```sql
-- ============================================================
-- MU Travel — tambahan skema v2: log chat & histori eskalasi
-- Jalankan SESUDAH supabase-schema.sql, di SQL Editor yang sama.
-- Arahan Yang Mulia 12 Des 2026: laporan eskalasi ke admin
-- wajib membawa log/histori percakapan calon jamaah.
-- ============================================================

-- Log semua pesan bot (masuk & keluar)
create table if not exists public.mu_chat_log (
  id          uuid primary key default gen_random_uuid(),
  nomor_hp    text not null,               -- nomor lawan bicara (jamaah/mitra)
  arah        text not null check (arah in ('masuk','keluar')),
  pengirim    text not null check (pengirim in ('jamaah','mitra','bot','admin')),
  jenis       text not null default 'teks', -- teks | foto | dokumen | voice | lokasi
  isi         text,                         -- teks pesan / keterangan media
  eskalasi_id uuid references public.mu_eskalasi(id),
  created_at  timestamptz not null default now()
);
create index if not exists mu_chat_log_nomor_waktu
  on public.mu_chat_log (nomor_hp, created_at desc);

-- Histori yang dilaporkan ke admin disimpan apa adanya di baris eskalasi
alter table public.mu_eskalasi
  add column if not exists histori jsonb,          -- [{waktu, pengirim, isi}, ...]
  add column if not exists jumlah_pesan_histori int,
  add column if not exists dilaporkan_at timestamptz,
  add column if not exists ditangani_oleh text;    -- nomor admin yang mengambil alih

-- Terkunci dari publik: tanpa policy = hanya service_role (bot)
alter table public.mu_chat_log enable row level security;
```

## supabase-schema-v3-mitra.sql

```sql
-- ============================================================
-- MU Travel — tambahan skema v3: portofolio mitra massal
-- Jalankan SESUDAH supabase-schema.sql dan v2.
-- Arahan Yang Mulia 12 Des 2026: mini web portofolio untuk
-- semua mitra, bisa di-generate massal dari ketentuan data.
-- ============================================================

alter table public.mu_mitra
  add column if not exists slug text unique,          -- alamat: /mitra/<slug>
  add column if not exists kode_mitra text unique,    -- MU-001, MU-002, ...
  add column if not exists pengalaman_sejak int,      -- tahun
  add column if not exists jumlah_jamaah_dibantu int default 0,
  add column if not exists instagram text,
  add column if not exists facebook text,
  add column if not exists alamat_layanan text;

-- Kode mitra otomatis berurutan: MU-001, MU-002, ...
create sequence if not exists public.mu_mitra_kode_seq;
alter table public.mu_mitra
  alter column kode_mitra set default
    'MU-' || lpad(nextval('public.mu_mitra_kode_seq')::text, 3, '0');

-- Testimoni bisa dikaitkan ke mitra tertentu (portofolio mitra)
alter table public.mu_testimoni
  add column if not exists mitra_id uuid references public.mu_mitra(id);
```

## supabase-schema-v4-panggilan.sql

```sql
-- MU Travel — tambahan skema v4: panggilan kehormatan
-- Jalankan sesudah v1-v3.
-- Arahan Yang Mulia 12 Des 2026: CS memakai Bapak/Ibu/Umi/Bunda dst,
-- tidak pernah "abang".
alter table public.mu_mitra
  add column if not exists panggilan text;   -- Bapak / Ibu / Umi / Bunda / Abi / ...
alter table public.mu_leads
  add column if not exists panggilan text;   -- panggilan calon jamaah, diingat bot
alter table public.mu_eskalasi
  add column if not exists panggilan text;   -- untuk laporan ke admin
```

## supabase-schema-v5-panggilan-otomatis.sql

```sql
-- ============================================================
-- MU Travel — tambahan skema v5: panggilan kehormatan otomatis
-- Jalankan sesudah v1-v4.
-- Pola seperti masbot (tabel panggilan_kehormatan): bot membaca
-- nama profil WA (pushName), menebak jenis kelamin, gagal tebak
-- memakai Bapak/Ibu. Permintaan khusus jamaah ("panggil saya
-- Umi Siti") disimpan bot secara mandiri dan selalu menang.
-- ============================================================

create table if not exists public.mu_panggilan (
  nomor_hp            text primary key,      -- 62xxxxxxxxxxx
  nama_profil_wa      text,                  -- pushName terakhir yang terbaca
  panggilan           text not null,         -- contoh: Umi Siti / Bapak Ahmad / Bapak/Ibu
  jenis_kelamin       text check (jenis_kelamin in ('laki-laki','perempuan','tidak_diketahui')),
  sumber              text not null,         -- permintaan_jamaah | data_mitra | tebakan_profil | bawaan
  keyakinan           numeric,               -- 0..1 untuk tebakan profil
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);

-- Terkunci dari publik: hanya bot (service_role)
alter table public.mu_panggilan enable row level security;
```


---

## Tambahan 12 Desember 2026 malam — Pengaturan persona via WA admin

Keputusan Yang Mulia: persona, nama panggilan bot, dan parameter lain bisa
disimpan dan di-custom langsung via WhatsApp, seperti penamaan abang.
Bedanya, perintah setup hanya diterima dari nomor admin.

- Perintah pengaturan HANYA dari nomor terdaftar di `mu_admin` (whitelist),
  hanya lewat japri. Nomor lain diperlakukan sebagai jamaah biasa.
- Dua tingkat: `pemilik` (semua, termasuk tambah/hapus admin) dan `admin`
  (pengaturan harian).
- Contoh: `!set nama Nur`, `!set persona ramah dan sabar`,
  `!set sapaan ...`, `!set jam 08.00-20.00`, `!set pesan-eskalasi ...`,
  `!pengaturan`, `!reset <parameter>`, `!riwayat-pengaturan`,
  `!admin tambah/hapus/daftar`.
- Ganti nama/persona memakai pratinjau + konfirmasi `YA`/`BATAL`.
- Semua perubahan tercatat di `mu_pengaturan_log` (siapa, kapan, nilai lama,
  nilai baru), bisa di-rollback.
- TIDAK perlu restart: persona/nama adalah teks di database yang dirakit ke
  prompt setiap balasan. Cache pengaturan 1 menit atau diperbarui seketika
  saat admin mengubah. Restart hanya untuk perubahan kode.
- Pemisahan dari awal (beda dengan masbot yang personanya di kode dan vira
  yang setengah di Drive): di kode hanya pagar dan rangka (jawab dari
  database, jangan mengarang harga, wajib eskalasi, format menu) yang tidak
  bisa diubah admin; di database semua kepribadian (nama, persona, sapaan,
  panggilan default, jam layanan, pesan eskalasi, penutup).
- Panggilan per jamaah tetap: permintaan khusus tersimpan di `mu_panggilan`,
  admin menimpa dengan `!panggilan 62812xxxxxxx Umi Siti`.
- Rincian: `pengaturan-admin-via-wa.md`.
  Skema: `supabase-schema-v6-pengaturan-admin.sql` (tabel `mu_admin`,
  `mu_pengaturan`, `mu_pengaturan_log`; jalankan sesudah v1-v5).
