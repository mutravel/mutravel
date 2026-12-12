# Mini Web Portofolio Mitra — Generate Massal

Arahan Yang Mulia, 12 Des 2026: mini web ke depan dibuat untuk SEMUA mitra
kerja, semacam portofolio tiap mitra, dan harus bisa di-generate massal
dengan memasukkan ketentuan tertentu.
Penegasan Yang Mulia (12 Des 2026 malam): mini web DIKHUSUSKAN untuk tiap
mitra, karena web induk MU Travel sudah ada (travelmunyata.com). Jadi
profil dan kontak mitra tampil DI ATAS (bagian pertama halaman), baru
disusul paket, testimoni, dan keterangan MU Travel ringkas di bawah.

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
- foto_url (foto profil) — formulir pendaftaran mitra di mini web meminta
  foto mitra secara OPSIONAL untuk ditampilkan di mini web (arahan Yang
  Mulia 12 Des 2026); tanpa foto, portofolio tampil dengan inisial nama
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
