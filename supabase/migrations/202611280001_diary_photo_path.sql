-- Allow a diary entry to have one private photo, matching milestone photo support.
alter table public.diary_entries add column if not exists photo_path text;
