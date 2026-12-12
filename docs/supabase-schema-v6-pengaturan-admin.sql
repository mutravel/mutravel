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
