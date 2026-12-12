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
