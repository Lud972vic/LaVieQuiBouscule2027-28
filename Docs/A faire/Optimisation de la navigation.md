# Optimisation de la navigation

Projet : `LaVieQuiBouscule`
Noté le 13 décembre 2026 pour la séance du 14 décembre.

## Constat

La navigation entre les écrans n'est pas fluide (transitions, changements
d'onglet, ouverture des pages lourdes).

## À faire ensemble

1. Mesurer avant d'optimiser : comparer le mode debug actuel avec un build
   release (`flutter build web --release`), car le web debug (DDC) est
   nettement plus lent et ne représente pas les performances réelles.
2. Profiler avec DevTools : onglet Performance, chercher les frames > 16 ms,
   les rebuilds excessifs et les images/illustrations qui bloquent.
3. Pistes : transitions de `go_router` et du shell, animations de
   `ui/app_motion.dart`, particules, providers `autoDispose` rechargés à
   chaque écran, listes non paresseuses, SVG/PNG non mis en cache.
4. Vérifier ensuite sur mobile et sur le NAS (CPU limité), pas seulement
   sur le poste de développement.
