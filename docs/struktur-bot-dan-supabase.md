# Struktur Bot CS MU Travel + Struktur Supabase

Hasil analisa percakapan Proyek CS MU Travel 12 Desember 2026 dari awal,
termasuk tambahan malam: pengaturan persona via WA admin.
Status: rancangan, belum dibangun. Bot MU belum live, Supabase belum dibuat.

## 1. Gambaran besar

```
Calon jamaah / mitra (WhatsApp)
        |
        v
gateway2  sesi "mutravel"  (nomor bot baru, terpisah dari vira/masbot)
        |  webhook localhost
        v
bot-mu (Node.js, PM2)  ----> one-api (token khusus MU, grup mutravel)
        |                         |
        |                         v
        |                    Gemini project MU (produksi)
        v
Supabase project mutravel-cs (Singapore)
        ^
        | baca publik (anon, RLS)
Mini web mitra <slug>.mutravel.cloud (contoh pola, domain belum dibeli)

Sumber paket: travelmunyata.com -> sinkron 4x/hari + !sinkron -> mu_paket
Admin: japri perintah pengaturan/eskalasi, hanya nomor mu_admin
```

Prinsip yang sudah dikunci Yang Mulia:

- Wajah vira (CS nasabah + eskalasi), mesin masbot (database, state persisten,
  notifikasi admin, status, cron).
- Jawab HANYA dari database. Di luar data: eskalasi, jangan mengarang.
  Haji, syarat dokumen, DP/pembayaran, refund, itinerary belum ada di web
  resmi, jadi wajib eskalasi sampai PIC mengisi data.
- Sapaan kehormatan Bapak/Ibu/Umi/Bunda/Abi/Ayah, bot menyebut diri "kami",
  tidak pernah "abang". Panggilan ditebak dari nama profil WA, gagal tebak
  Bapak/Ibu, permintaan khusus jamaah disimpan bot dan selalu menang.
- Menu statis `!menu` (tidak peka huruf besar/kecil), balas angka, `0` menu
  utama, `CS`/`ADMIN` eskalasi, `DAFTAR` lead + eskalasi, `LANJUT` testimoni.
- Eskalasi wajib membawa histori percakapan ke nomor admin.
- Data mitra (nama + HP) wajib ikut di eskalasi.
- Paket selalu sinkron web resmi; konflik data ditahan, tidak dijawab.
- Mini web khusus per mitra, profil + kontak mitra di atas, isi web utama di
  bawah. Halaman publik TIDAK menampilkan sistem/bot/perintah internal.
- Persona, nama bot, parameter di-custom admin via WA, tanpa restart.
- Produksi di VPS terpisah dari masjid/JP, port tertutup, mini web di balik
  Cloudflare, kuota AI terpisah, developer web MU tidak diberi akses server.
- Tarif penawaran: setup minimum Rp2jt, VPS Rp120rb/bln, maintenance
  Rp380rb/bln, total Rp500rb/bln, dikemas dengan harga resmi pasar sebagai
  pembanding dan harga perkenalan terkunci 12 bulan.

## 2. Struktur bot (kode)

Satu proses Node.js `bot-mu`, diuji lokal dulu, baru VPS.

```
bot-mu/
  botmu.js      SEMUA logika bot dalam satu file, seperti masbot/vira:
                webhook, router, menu, AI, panggilan, eskalasi, mitra,
                perintah admin, anti-spam, log
  sinkron.js    tarik paket web resmi (cron terpisah, boleh gagal sendiri
                tanpa menjatuhkan bot chat)
  .env          rahasia, tidak pernah masuk chat/Git
  package.json
```

Catatan penyederhanaan (Yang Mulia, 12 Des 2026 malam): rancangan awal
memecah bot jadi belasan file .js, itu terlalu banyak untuk pola kerja
Yang Mulia yang terbiasa satu file seperti masbotv36.js dan vira3.js.
Dipadatkan jadi 2 file kode saja. Di dalam botmu.js fungsi-fungsinya tetap
berkelompok rapi per bagian dengan penanda komentar besar, jadi patch parsial
tetap gampang dicari. Sinkron dipisah karena jalan terjadwal dan kegagalannya
tidak boleh mengganggu chat jamaah.

### Urutan router tiap pesan masuk

1. Catat ke `mu_chat_log` (termasuk media sebagai penanda).
2. Anti-spam: nomor flooding diabaikan sementara, menu statis tetap jalan.
3. Nomor admin + perintah `!...` -> jalur admin (japri saja).
4. Nomor sedang ditangani admin (eskalasi aktif) -> AI diam, pesan diteruskan
   ke admin; balasan admin diteruskan ke jamaah.
5. `!menu` / angka sesuai state / `0` / `LANJUT` -> menu statis dari DB,
   tanpa AI.
6. `CS` / `ADMIN` / `DAFTAR` / negosiasi / komplain / di luar database ->
   eskalasi + histori.
7. Permintaan panggilan khusus ("panggil saya Umi Siti") -> simpan, konfirmasi.
8. Teks bebas -> AI menjawab hanya dari data DB, ditutup peringatan harga/
   kursi dapat berubah dan dikonfirmasi admin.

### Yang di kode vs di database

- Kode (pagar, tidak bisa diubah admin): jawab dari database, larangan
  mengarang, kewajiban eskalasi, format menu, anti-spam, whitelist admin.
- Database (kepribadian, di-custom via WA): nama bot, persona, sapaan,
  panggilan default, jam layanan, pesan luar jam, pesan eskalasi, penutup,
  batas emoji, bahasa. Ganti isi tidak perlu restart.

### Cron bot

- Sinkron paket 05.00, 11.00, 17.00, 23.00 WIB + manual `!sinkron`.
- Laporan harian ke admin: lead baru, eskalasi menunggu, sinkron gagal.
- Pembersihan `mu_chat_log` lebih dari 90 hari, kecuali histori eskalasi/lead.
- Cek sesi WA terputus -> alert ke WhatsApp Yang Mulia.

## 3. Struktur Supabase (project mutravel-cs)

Skema dijalankan berurutan v1 sampai v7. Semua tabel awalan `mu_`, RLS aktif.

### Kelompok data publik (mini web boleh baca via anon)

| Tabel | Isi | Catatan |
|---|---|---|
| `mu_perusahaan` | profil, izin PPIU/PIHK, alamat, kontak | 1 baris |
| `mu_paket` | paket aktif, harga Quad/Triple/Double, kursi, hotel, maskapai | kunci sinkron `departure_id`, status aktif/nonaktif/perlu_verifikasi |
| `mu_fasilitas` | termasuk / belum termasuk | |
| `mu_mitra` | nama, HP unik 62..., kota, slug, kode MU-001, foto, bio, pengalaman, jumlah jamaah, sosmed, alamat layanan, tampil_di_web | publik hanya aktif + izin tampil; HP publik hanya dengan izin mitra |
| `mu_testimoni` | testimoni jamaah, mitra_id opsional | publik hanya yang ditampilkan |

### Kelompok terkunci (hanya bot service_role)

| Tabel | Isi | Catatan |
|---|---|---|
| `mu_faq` | tanya-jawab resmi termasuk doa/manasik setelah disetujui PIC | tidak publik |
| `mu_leads` | calon jamaah DAFTAR, paket minat, mitra, panggilan | |
| `mu_eskalasi` | alasan, status, snapshot mitra nama+HP, histori jsonb, ditangani_oleh | snapshot tidak berubah walau mitra diedit |
| `mu_chat_log` | semua pesan masuk/keluar per nomor | retensi 90 hari |
| `mu_panggilan` | panggilan per nomor, sumber, keyakinan tebakan | permintaan jamaah selalu menang |
| `mu_sinkron_log` | hasil tiap sinkron paket | gagal -> bot pakai data terakhir + notif admin |
| `mu_admin` | nomor admin, nama, tingkat pemilik/admin, aktif | whitelist perintah WA |
| `mu_pengaturan` | kunci-nilai persona/nama/parameter | dibaca bot, cache 1 menit |
| `mu_pengaturan_log` | siapa mengubah apa, nilai lama/baru | rollback |
| `mu_sesi` | state menu/eskalasi per nomor + kedaluwarsa | v7, tahan restart |
| `mu_materi` | doa/manasik/jadwal menu 5 | v7, hanya status disetujui yang dikirim |
| `mu_audit` | audit admin umum (mitra, eskalasi, admin) | v7 |

### Relasi

- `mu_testimoni.mitra_id` -> `mu_mitra.id`
- `mu_leads.mitra_id`, `mu_eskalasi.mitra_id` -> `mu_mitra.id`
  plus snapshot nama/HP di baris eskalasi.
- `mu_chat_log.nomor_hp`, `mu_panggilan.nomor_hp`, `mu_admin.nomor_hp`
  semua format 62... tanpa tanda +.
- Foto mitra: Supabase Storage bucket publik, URL disimpan di `mu_mitra`.

### Kunci dan rahasia

- Yang Mulia membuat project dan menjalankan SQL sendiri.
- Ke abang hanya Project URL + anon key.
- `service_role` dan password database tidak lewat chat, langsung ke `.env`
  VPS saat pemasangan.

## 4. Celah yang ketemu dari analisa — celah 1-5 ditutup skema v7

`supabase-schema-v7-penutup-celah.sql` (dibuat malam yang sama) menutup
celah 1-5 di bawah: tabel `mu_sesi`, `message_id` unik di `mu_chat_log`,
tabel `mu_materi`, kolom opt-in broadcast di `mu_panggilan`, dan tabel
`mu_audit`. Celah 6 (backup) dan 7 (uji lokal) tetap prosedur operasional.

1. **State menu/eskalasi persisten.** State per nomor (menu terakhir, sedang
   ditangani admin) sekarang dirancang di memori 30 menit. Kalau bot restart,
   state hilang dan balasan angka jamaah bisa salah tafsir. Usul tabel
   `mu_sesi` (nomor, state, konteks, eskalasi_id, kedaluwarsa).
2. **Anti-duplikat pesan.** Gateway bisa mengirim webhook yang sama dua kali.
   Simpan `message_id` WA di `mu_chat_log` unik, abaikan yang sudah diproses,
   pola status-duka/status-kas masbot.
3. **Materi doa/manasik.** Menu 5 butuh materi resmi PIC/ustadz. `mu_faq`
   bisa menampung, tapi lebih rapi tabel `mu_materi` berkategori
   doa/manasik/jadwal dengan status disetujui.
4. **Persetujuan broadcast.** Belum ada penanda jamaah setuju menerima
   broadcast. Tambah kolom opt-in di `mu_panggilan` atau tabel kontak,
   supaya broadcast tidak jadi spam dan nomor bot aman.
5. **Audit admin selain pengaturan.** Tambah/hapus mitra dan selesai eskalasi
   sebaiknya ikut tercatat, bisa memakai `mu_pengaturan_log` diperluas atau
   tabel `mu_audit` umum.
6. **Backup.** Ekspor berkala tabel terkunci (leads, eskalasi, mitra) ke
   tempat Yang Mulia, karena data jamaah adalah aset MU Travel.
7. **Uji lokal wajib.** Simulasi router, menu, eskalasi, !set, sinkron dengan
   data contoh sebelum menyentuh nomor live, seperti uji lokal masbot/vira.

## 5. Urutan bangun yang aman

1. Yang Mulia buat Supabase `mutravel-cs` Singapore, jalankan v1-v7,
   kirim Project URL + anon key.
2. Isi admin pertama sebagai pemilik, data mitra awal bila ada.
3. Abang bangun bot-mu lokal + simulasi, mini web disambungkan ke Supabase.
4. Uji nomor bot baru di gateway2 sesi mutravel, tanpa mengganggu vira.
5. Verifikasi 2 data konflik paket ke MU Travel, isi FAQ resmi dari PIC.
6. Produksi: VPS terpisah Paket M, port tertutup, Cloudflare, Gemini project
   MU, token one-api khusus, kontrak tertulis, serah terima nomor bot saja.
