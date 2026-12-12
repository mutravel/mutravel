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
