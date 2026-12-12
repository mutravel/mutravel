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
   `supabase-schema-v5-panggilan-otomatis.sql` (tabel mu_panggilan), lalu
   `supabase-schema-v6-pengaturan-admin.sql` (persona/nama/parameter
   di-custom admin via WA; tabel mu_admin, mu_pengaturan, mu_pengaturan_log),
   lalu `supabase-schema-v7-penutup-celah.sql` (state persisten mu_sesi,
   anti-duplikat message_id, materi doa/manasik mu_materi, opt-in
   broadcast, audit admin mu_audit)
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

## Catatan akun (12 Des 2026 malam)
Satu akun Supabase bisa memegang project masjid dan mutravel-cs sekaligus,
batas paket gratis 2 project aktif. Namun karena ini project klien, pilihan
paling bersih untuk produksi: organisasi/akun milik MU Travel, Yang Mulia
diundang sebagai admin, supaya serah terima data tinggal cabut akses dan
tidak campur data masjid. Pilot boleh akun yang sama dulu; keputusan akun
final sebelum kontrak jalan.
