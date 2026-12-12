-- ============================================================
-- MU Travel CS Bot - SQL LENGKAP v1 sampai v7 (satu kali tempel)
-- Project mutravel-cs, region Singapore, 12 Desember 2026
-- Cara pakai: Supabase > SQL Editor > New query > tempel SEMUA > Run
-- Jalankan SEKALI di project baru. Kalau error di tengah, kirim pesan
-- errornya ke abang, jangan Run ulang membabi buta (policy/data awal dobel).
-- ============================================================


-- ==================== supabase-schema.sql ====================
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


-- ==================== supabase-schema-v2-eskalasi.sql ====================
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


-- ==================== supabase-schema-v3-mitra.sql ====================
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


-- ==================== supabase-schema-v4-panggilan.sql ====================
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


-- ==================== supabase-schema-v5-panggilan-otomatis.sql ====================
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


-- ==================== supabase-schema-v6-pengaturan-admin.sql ====================
-- MU Travel CS Bot — Schema v6: pengaturan via WA admin
-- Jalankan sesudah v1-v5 di Supabase SQL Editor project mutravel-cs.
-- Persona, nama bot, sapaan, dan parameter lain bisa di-custom admin
-- langsung dari WhatsApp. Hanya nomor di mu_admin yang diterima bot.

create table if not exists public.mu_admin (
  nomor_hp text primary key,
  nama text not null,
  tingkat text not null default 'admin' check (tingkat in ('pemilik','admin')),
  aktif boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.mu_pengaturan (
  kunci text primary key,
  nilai text not null,
  keterangan text,
  diubah_oleh text,
  updated_at timestamptz not null default now()
);

create table if not exists public.mu_pengaturan_log (
  id bigint generated always as identity primary key,
  kunci text not null,
  nilai_lama text,
  nilai_baru text,
  diubah_oleh text not null,
  created_at timestamptz not null default now()
);

alter table public.mu_admin enable row level security;
alter table public.mu_pengaturan enable row level security;
alter table public.mu_pengaturan_log enable row level security;
-- Tanpa policy publik: hanya bot (service_role) yang bisa membaca/menulis.

insert into public.mu_pengaturan (kunci, nilai, keterangan) values
  ('nama_bot', 'CS MU Travel', 'Nama panggilan bot'),
  ('persona', 'Ramah, sabar, sopan, bahasa sederhana. Menyebut diri kami. Tidak memakai kata abang, kak, sis, bro, aku.', 'Gaya bicara bot'),
  ('sapaan_pembuka', 'Assalamu''alaikum warahmatullahi wabarakatuh', 'Sapaan pembuka'),
  ('panggilan_default', 'Bapak/Ibu', 'Panggilan bila tebakan profil gagal'),
  ('jam_layanan', '08.00-20.00', 'Jam admin siap eskalasi'),
  ('pesan_luar_jam', 'Mohon maaf, saat ini di luar jam layanan admin. Pesan Bapak/Ibu tetap kami terima dan akan dibalas pada jam layanan.', 'Balasan di luar jam'),
  ('pesan_eskalasi', 'Baik, kami sambungkan ke admin MU Travel. Mohon ditunggu sebentar.', 'Pesan saat eskalasi'),
  ('penutup', 'Wassalamu''alaikum warahmatullahi wabarakatuh, MU Travel Jember', 'Tanda tangan penutup'),
  ('emoji_maks', '1', 'Maksimal emoji per pesan'),
  ('bahasa', 'id', 'Bahasa utama')
on conflict (kunci) do nothing;

-- Admin pertama (pemilik) diisi manual oleh Yang Mulia, contoh:
-- insert into public.mu_admin (nomor_hp, nama, tingkat)
-- values ('62812xxxxxxx', 'Admin Creator', 'pemilik');


-- ==================== supabase-schema-v7-penutup-celah.sql ====================
-- ============================================================
-- MU Travel — tambahan skema v7: penutup celah analisa struktur
-- Jalankan SESUDAH v1-v6 di Supabase SQL Editor project mutravel-cs.
-- Menutup celah 1-5 dari struktur-bot-dan-supabase.md (12 Des 2026):
--   1. state menu/eskalasi persisten (mu_sesi)
--   2. anti-duplikat webhook (message_id unik di mu_chat_log)
--   3. materi doa/manasik resmi PIC (mu_materi)
--   4. persetujuan broadcast (kolom opt-in di mu_panggilan)
--   5. audit admin umum (mu_audit)
-- Celah 6 (backup berkala) dan 7 (uji lokal) adalah prosedur
-- operasional, bukan tabel, jadi tidak ada di file ini.
-- ============================================================

-- 1. State percakapan persisten per nomor.
--    Bot restart tidak lagi menghilangkan posisi menu jamaah
--    atau status "sedang ditangani admin".
create table if not exists public.mu_sesi (
  nomor_hp     text primary key,            -- 62xxxxxxxxxxx
  state        text not null default 'bebas',
               -- bebas | menu_utama | menu_paket | menu_testimoni |
               -- menu_manasik | menunggu_mitra | ditangani_admin
  konteks      jsonb not null default '{}'::jsonb,
               -- mis. {paket_id, halaman_testimoni, mitra_id}
  eskalasi_id  uuid references public.mu_eskalasi(id),
  kedaluwarsa  timestamptz,                 -- state menu hangus sesudah ini
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index if not exists mu_sesi_kedaluwarsa
  on public.mu_sesi (kedaluwarsa);

-- 2. Anti-duplikat pesan masuk.
--    Gateway bisa mengirim webhook yang sama dua kali; bot menyimpan
--    message_id WA dan mengabaikan yang sudah pernah diproses.
alter table public.mu_chat_log
  add column if not exists message_id text;
create unique index if not exists mu_chat_log_message_id_unik
  on public.mu_chat_log (message_id)
  where message_id is not null;

-- 3. Materi resmi menu 5 (doa & bimbingan manasik).
--    Hanya materi berstatus 'disetujui' yang boleh dikirim bot,
--    supaya isi doa/manasik selalu persetujuan PIC/ustadz.
create table if not exists public.mu_materi (
  id             uuid primary key default gen_random_uuid(),
  kategori       text not null
                 check (kategori in ('doa','manasik','jadwal')),
  judul          text not null,
  isi            text not null,
  urutan         int not null default 0,
  status         text not null default 'draf'
                 check (status in ('draf','disetujui','nonaktif')),
  disetujui_oleh text,                      -- nama PIC/ustadz penyetuju
  disetujui_at   timestamptz,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index if not exists mu_materi_kategori_urutan
  on public.mu_materi (kategori, status, urutan);

-- 4. Persetujuan broadcast per nomor.
--    Broadcast hanya ke nomor setuju_broadcast = true, supaya
--    nomor bot tidak kena laporan spam. Jamaah bisa berhenti
--    kapan saja (mis. balas STOP), dicatat waktunya.
alter table public.mu_panggilan
  add column if not exists setuju_broadcast boolean not null default false,
  add column if not exists setuju_broadcast_at timestamptz,
  add column if not exists sumber_persetujuan text,
  add column if not exists berhenti_broadcast_at timestamptz;

-- 5. Audit admin umum, di luar pengaturan persona.
--    Mencatat tambah/ubah/hapus mitra, selesai eskalasi,
--    tambah/hapus admin, dan aksi admin lain: siapa, kapan, apa.
create table if not exists public.mu_audit (
  id           bigint generated always as identity primary key,
  aktor_nomor  text not null,               -- nomor admin pelaku
  aktor_nama   text,
  aksi         text not null,
               -- mitra_tambah | mitra_ubah | mitra_hapus |
               -- eskalasi_selesai | admin_tambah | admin_hapus | lain
  objek_tabel  text,
  objek_id     text,
  rincian      jsonb,
  created_at   timestamptz not null default now()
);
create index if not exists mu_audit_waktu
  on public.mu_audit (created_at desc);

-- Semua tabel baru terkunci dari publik:
-- tanpa policy = hanya bot (service_role) yang bisa membaca/menulis.
alter table public.mu_sesi   enable row level security;
alter table public.mu_materi enable row level security;
alter table public.mu_audit  enable row level security;

