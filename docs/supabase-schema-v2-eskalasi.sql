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
