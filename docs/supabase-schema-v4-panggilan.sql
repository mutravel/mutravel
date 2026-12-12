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
