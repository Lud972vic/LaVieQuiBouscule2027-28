# IA locale dans Docker

## Choix
- **Ollama** : chat/embeddings, API `/v1` et `/api/chat`.
- **Speaches** : Whisper compatible OpenAI.
- **CPU par défaut** : Docker Desktop Windows ne peut pas passer le GPU AMD
  (`/dev/kfd` absent). Un override Linux/ROCm est fourni.

## Lancer
```bash
docker compose -f docker-compose.ai.yml up -d
```

Télécharger un modèle de chat :
```bash
docker exec LaVieQuiBousculeIA-ollama ollama pull qwen2.5:7b
```

Pour un modèle plus capable :
```bash
docker exec LaVieQuiBousculeIA-ollama ollama pull qwen2.5:14b
```

Whisper télécharge son modèle au premier appel.

## Basculer l’application sur Ollama
```sql
update public.app_settings set value='ollama' where key='ai_provider';
update public.app_settings set value='http://ollama:11434' where key='ollama_url';
update public.app_settings set value='qwen2.5:7b' where key='ollama_chat_model';
update public.app_settings
set value='http://speaches:8000/v1/audio/transcriptions'
where key='whisper_url';
update public.app_settings set value='true' where key='ai_enabled';
```

Vérifier :
- `http://localhost:11434/api/tags`
- `http://localhost:8000/health`
- `/assistant` → carte santé.

## GPU AMD (Linux uniquement)
```bash
docker compose -f docker-compose.ai.yml -f docker-compose.ai.gpu.yml up -d
```
Nécessite ROCm, `/dev/kfd`, `/dev/dri` et le groupe `video`.
Sur Windows, garder le CPU ou LM Studio natif pour l’iGPU.

## Volumes
- `laviequibousculeia_ollama_data` : modèles Ollama.
- `laviequibousculeia_speaches_data` : modèles Whisper.
Ils survivent aux `docker compose down` (mais pas à `down -v`).

## Arrêt
```bash
docker compose -f docker-compose.ai.yml down
```

## Dépannage
- `ollama: command not found` → image non téléchargée.
- `connection refused` → conteneur arrêté ou mauvais réseau.
- `model not found` → `ollama pull` manquant.
- Lent → CPU normal ; réduire le modèle ou passer Linux/ROCm.
