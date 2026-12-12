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
