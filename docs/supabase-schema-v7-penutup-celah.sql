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
