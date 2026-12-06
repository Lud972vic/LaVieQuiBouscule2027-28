# Tests automatiques — ce qui l’est, ce qui reste manuel

## Lancer

```powershell
cd C:\Users\Lud972vic\Documents\LaVieQuiBouscule
powershell -ExecutionPolicy Bypass -File scripts/run-demo-tests.ps1
```

Sans rebuild web :

```powershell
powershell -ExecutionPolicy Bypass -File scripts/run-demo-tests.ps1 -SkipBuild
```

## Automatisé

| Domaine | Vérification |
|---|---|
| Analyse Flutter | `flutter analyze` |
| Tests unitaires/widget | `flutter test` (23 tests) |
| Build web | `flutter build web --release` |
| Premium | Bob est Premium, Alice est gratuite |
| Gate Premium | écriture d’Alice refusée (`42501`) |
| Quota | upload > 250 Go refusé (`54000`) |
| Libération date fixe | message échu passe en `released` |
| Auto-review admin | un admin ne peut pas traiter son propre dossier |
| RLS / base | smoke SQL en transaction, rollback final |

Le smoke SQL est dans `supabase/tests/smoke.sql`. Il ne modifie rien : tout est annulé par `rollback`.

## Manuel (non automatisable en local sans infrastructure)

| Domaine | Pourquoi |
|---|---|
| Caméra / micro | permissions navigateur et matériel |
| Stripe Checkout | paiement réel test, webhook et portail |
| MFA TOTP | application d’authentification et QR code |
| Resend | domaine, clé API et webhook externe |
| LM Studio / Whisper | modèles locaux et matériel |
| Sauvegarde/restauration | Docker, fichiers Storage, base de test |
| Visuel / accessibilité | rendu, contraste, lecteur d’écran |
| Emails Mailpit | vérification visuelle de la boîte |
| Exports ZIP/PDF | contenu binaire et téléchargement navigateur |

## Plan complet

Le plan manuel détaillé reste `Docs/TEST/DEMO_TEST_PLAN.md`. Le script automatique couvre les fondations ; le plan manuel couvre les parcours visuels et externes.
