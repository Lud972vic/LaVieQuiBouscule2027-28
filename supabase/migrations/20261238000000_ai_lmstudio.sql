-- =====================================================================
-- Bascule IA locale vers LM Studio (D-73)
-- LM Studio expose une API compatible OpenAI sur /v1.
-- =====================================================================

insert into public.app_settings (key, value) values
  ('ai_provider', 'lmstudio'),
  ('lmstudio_url', 'http://host.docker.internal:1234/v1'),
  ('lmstudio_chat_model', 'local-model'),
  ('lmstudio_embedding_model', 'text-embedding-nomic-embed-text-v1.5')
on conflict (key) do nothing;
