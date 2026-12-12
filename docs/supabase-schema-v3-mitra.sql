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
