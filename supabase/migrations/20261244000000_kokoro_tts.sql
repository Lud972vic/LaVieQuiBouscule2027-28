-- Kokoro TTS local (D-76).
insert into public.app_settings (key, value) values
  ('tts_enabled', 'true'),
  ('kokoro_url', 'http://kokoro:8880/v1'),
  ('kokoro_model', 'kokoro'),
  ('kokoro_voice', 'ff_siwis')
on conflict (key) do nothing;
