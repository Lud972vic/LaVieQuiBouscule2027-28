-- =====================================================================
-- FAQ : mise à jour back-office, Profil, PDF audio et IA locale (D-81)
-- =====================================================================

-- Une seule réponse par question, pour pouvoir mettre à jour sans doublon.
delete from public.faq_entries a
using public.faq_entries b
where a.id > b.id and a.question = b.question;

create unique index if not exists faq_entries_question_uidx
  on public.faq_entries (question);

insert into public.faq_entries (category, question, answer, keywords) values
('Compte', 'Comment changer mon nom ou ma photo ?',
 'Profil → Votre identité pour le nom. La photo se change depuis l’avatar du bandeau Profil. Les réglages plus avancés sont regroupés dans les blocs Transmission, Préférences et Administration.',
 'profil nom photo avatar identité'),
('Compte', 'Qu’est-ce que la MFA admin ?',
 'Une double authentification TOTP obligatoire pour toutes les actions admin : utilisateurs, abonnements, modération, audit, alertes et actes de décès. Elle s’enrôle dans Profil → Administration → Sécurité admin. Sans AAL2, les RPC admin refusent l’accès.',
 'mfa totp admin sécurité aal2'),
('Transmission', 'Comment tester le kit ?',
 'Profil → Transmission → Kit de continuité → Tester le kit, puis collez les codes Base64 des parts A et B. Le test compare la clé reconstituée à la clé actuelle.',
 'test kit part code transmission'),
('IA', 'L’IA envoie-t-elle mes données dans le cloud ?',
 'Non. L’assistant utilise Ollama en local pour le texte, Speaches/Whisper pour la transcription et Kokoro pour la voix. Aucun appel cloud n’est nécessaire.',
 'ia locale ollama whisper kokoro cloud confidentialité'),
('IA', 'Pourquoi l’assistant ne répond pas ?',
 'Vérifiez que la stack IA Docker tourne (Ollama, Speaches, Kokoro), que `ai_enabled=true`, que `ollama_url` pointe vers `http://ollama:11434` et que les Edge Functions sont servies.',
 'ia ne répond pas ollama docker'),
('Sécurité', 'Que faire en cas de compte admin compromis ?',
 'Retirer `is_admin` depuis /admin/users, réinitialiser la MFA, consulter /admin/audit et /admin/alerts, puis faire tourner les secrets. Procédure dans Docs/OPS/RUNBOOKS.md.',
 'admin compromis incident sécurité'),
('Exploitation', 'Comment sauvegarder les données locales ?',
 'Lancer scripts/backup-local.ps1 : dump Postgres + Storage dans un ZIP, rétention 7 jours, puis trace dans backup_runs. Écran admin /admin/backup.',
 'sauvegarde backup restauration backup_runs'),
('Profil', 'Comment est organisé le Profil ?',
 'Le Profil garde l’identité, l’adresse et la confidentialité visibles. Les blocs Transmission (contacts, kit, messages), Préférences (Premium, IA, visites) et Administration (actes, sécurité, sauvegarde) sont dépliables.',
 'profil organisation bloc transmission préférences administration'),
('Administration', 'Qu’est-ce que le back-office admin ?',
 'Un hub /admin avec les compteurs, la gestion des utilisateurs, les abonnements, la modération, les alertes et l’export du journal d’audit. Toutes les actions sont protégées par is_admin, AAL2, session courte et rate limit.',
 'admin back-office hub utilisateurs abonnements modération alertes audit'),
('Administration', 'Comment suspendre ou réactiver un compte ?',
 'Admin → Utilisateurs → menu du compte → Suspendre ou Réactiver. La suspension bannit la connexion Auth et bloque aussi les écritures des sessions déjà ouvertes. Un admin ne peut pas se suspendre lui-même.',
 'suspendre réactiver compte utilisateur bannissement'),
('Administration', 'Comment réinitialiser la MFA d’un utilisateur ?',
 'Admin → Utilisateurs → menu du compte → Réinitialiser la MFA. Les facteurs TOTP sont supprimés ; la personne devra les réenrôler. Un admin ne peut pas réinitialiser sa propre MFA.',
 'réinitialiser mfa totp utilisateur'),
('Administration', 'Comment accorder un essai ou un geste commercial ?',
 'Admin → Abonnements → menu du compte → Offrir un essai ou Geste commercial. Le motif et la durée sont tracés dans subscription_events et le journal d’audit. Stripe reste la source de vérité.',
 'essai premium geste commercial abonnement'),
('Administration', 'Comment modérer un contenu signalé ?',
 'Un membre signale un message via ⋯ → Signaler. Admin → Modération permet de masquer, supprimer doucement ou classer le signalement. Le contenu masqué disparaît des lectures normales et chaque décision est auditée.',
 'modération signalement masquer supprimer'),
('Administration', 'Comment exporter le journal d’audit ?',
 'Admin → Alertes → Exporter le journal d’audit. Le CSV contient la date, l’acteur, l’action, le type, l’entité et les métadonnées. Le journal est append-only : modification et suppression sont refusées.',
 'audit export csv journal append-only'),
('Administration', 'Quelles alertes l’admin peut-il suivre ?',
 'Actes de décès en attente, e-mails en échec ou en plainte, signalements ouverts, comptes suspendus et dernière sauvegarde. Une sauvegarde de plus de 2 jours déclenche une alerte.',
 'alertes admin actes emails signalements sauvegarde'),
('Documents', 'Comment écouter un PDF ou un document ?',
 'Ouvrez l’aperçu du PDF ou du document puis cliquez sur « Écouter ». Le PDF est converti en texte par `ai-document-text`, puis lu par Kokoro. Les PDF scannés sans texte nécessitent encore de l’OCR.',
 'écouter pdf document audio kokoro ocr'),
('Discussion', 'Puis-je signaler un message ?',
 'Oui : appui long ou ⋯ sur un message qui n’est pas le vôtre, puis Signaler. Le signalement part dans la file de modération admin.',
 'signaler message modération'),
('IA', 'Comment fonctionne l’assistant local ?',
 'L’assistant cherche d’abord les réponses pertinentes dans la FAQ du projet, puis les injecte dans Ollama. Il répond à partir de cette base et doit dire lorsqu’il ne sait pas. La voix est générée par Kokoro.',
 'assistant local faq ollama kokoro')
on conflict (question) do update set
  category = excluded.category,
  answer = excluded.answer,
  keywords = excluded.keywords;
