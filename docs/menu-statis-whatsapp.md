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
