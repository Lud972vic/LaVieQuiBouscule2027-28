# Optimisation de la navigation

Projet : `LaVieQuiBouscule`
Noté le 13 décembre 2026, mesuré le 16 décembre 2026.

## Constat

La navigation entre les écrans paraissait peu fluide en développement.

## Mesures (16 décembre 2026)

Build release local, Chrome headless 1440×900, séquence accueil → cercles →
albums → histoire → profil → transmission → préférences → chat → accueil.

- **Chaque changement de page tient 60 fps** : écart maximal entre frames
  de 17 ms, aucune frame > 32 ms, aucun long task (> 50 ms).
- Les seuls long tasks mesurés (~300 ms) ont lieu au **démarrage** de
  l'application, pas pendant la navigation.
- Conclusion : la lenteur perçue vient du **mode debug web (DDC)**, pas de
  la navigation elle-même. Pour juger, utiliser le release :
  `powershell -ExecutionPolicy Bypass -File scripts/run-web-release.ps1`
  (sert sur http://localhost:8081).

## Optimisations appliquées

- Particules d'arrière-plan : 30 fps au lieu de 60, 22 particules au lieu
  de 30, `RepaintBoundary` autour du décor et des particules.
- `AppBackground` : décor (halos + particules) isolé du contenu pour que
  les rebuilds des écrans ne repeignent plus le fond.
- Animations de listes longues (« Notre histoire ») : seules les 10
  premières entrées sont animées, les suivantes s'affichent directement.
- `FadeSlideIn` : 420 ms au lieu de 520 ms, plus sec.

## Reste à faire

- Optimiser le **démarrage** (long tasks ~300 ms) : chargement des polices,
  préchauffage des providers, éventuellement différer les visites guidées.
- Vérifier sur mobile et sur le NAS (CPU limité), pas seulement sur le
  poste de développement.
