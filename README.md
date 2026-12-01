# Vitrine — La vie qui bouscule

Lien de la vitrine : https://lud972vic.github.io/LaVieQuiBouscule2027-28

Vitrine statique de pré-lancement, en français. Le projet est en cours et l’ouverture est prévue en 2027.

## Principes

- Aucun compte, aucun formulaire, aucune liste d’attente.
- Aucun analytics, aucun cookie de mesure, aucun traceur.
- Aucune collecte de données personnelle.
- Un seul lien de contact à venir : `contact@laviequibouscule.fr`.
- Les engagements non opérationnels sont formulés au futur.
- L’exemple Henri / Emma est fictif et identifié comme tel.
- Photographies d’illustration Unsplash, auto-hébergées, créditées et sans visage contemporain identifiable.
- Publication autorisée par D-35 pour la vitrine sans collecte ; toute collecte reste suspendue par D-34.

## Développement local

```bash
cd landing
npm install
npm run dev
```

Le site est servi sur `http://localhost:4321/`.

## Build de production

```bash
cd landing
npm run build
npm run preview
```

Pour reproduire l’URL GitHub Pages :

```powershell
$env:SITE_URL="https://lud972vic.github.io"
$env:BASE_PATH="/LaVieQuiBouscule/"
npm run build
npm run preview
```

Le site est alors servi sur `http://localhost:4321/LaVieQuiBouscule/`.

## Déploiement

Le workflow `.github/workflows/deploy-landing.yml` construit `landing/` et publie `landing/dist` sur GitHub Pages.

Prérequis :

1. Le dépôt est privé. GitHub Pages sur un dépôt privé nécessite un plan GitHub Pro ou Team.
2. Dans **Settings → Pages**, choisir **Source : GitHub Actions**.
3. Pousser un commit touchant `landing/` ou lancer le workflow manuellement.

L’URL attendue est `https://lud972vic.github.io/LaVieQuiBouscule/`.

## Limite connue : boîte e-mail non créée

Le domaine `laviequibouscule.fr` n’est pas enregistré au 1er décembre 2026 et n’a aucun DNS. La boîte `contact@laviequibouscule.fr` n’existe donc pas encore : le lien `mailto:` peut être inactif.

Le propriétaire a choisi de publier la vitrine avec cette adresse prévue (D-35). Avant de diffuser publiquement l’URL :

- réserver le domaine ;
- créer la boîte `contact@laviequibouscule.fr` (ou modifier `src/config.ts` avec une adresse réellement fonctionnelle) ;
- envoyer un message de test depuis l’extérieur.

L’adresse est centralisée dans `landing/src/config.ts`.

## Structure

```text
landing/
├── public/                 favicon, image de partage, robots.txt, sitemap.xml
├── src/
│   ├── assets/images/      photographies d’illustration (sources)
│   ├── components/         icônes et illustration du hero (variante)
│   ├── layouts/            gabarit HTML, métadonnées, polices
│   ├── pages/              accueil, crédits photo et pages légales
│   ├── styles/             feuille de style globale
│   └── config.ts           adresse de contact
├── CREDITS.md              provenance, licences et empreintes des photos
├── astro.config.mjs        site et base configurables par variables d’environnement
└── package.json
```

## Photographies

Les trois photos d’illustration sont des fichiers locaux dans `src/assets/images/`. Astro les
optimise en WebP et les sert depuis le site : aucune requête n’est envoyée à Unsplash lors d’une
visite. Les auteurs, les pages source, la licence et les empreintes sont consignés dans
[`CREDITS.md`](./CREDITS.md) et sur la page `/credits-photo/`.

Les photos ne représentent ni des clients, ni des utilisateurs, ni des témoignages. Les légendes
visibles le précisent et renvoient vers les crédits.

## Accessibilité

Objectif WCAG 2.2 AA :

- structure sémantique, lien d’évitement, navigation clavier ;
- contrastes renforcés pour les petits textes ;
- menu mobile avec `aria-expanded`, fermeture par Échap et retour du focus ;
- FAQ native sans JavaScript ;
- respect de `prefers-reduced-motion` ;
- photographies avec texte alternatif descriptif et crédit visible.

Un audit externe complet reste à faire avant l’ouverture, comme indiqué sur la page Accessibilité. Le contrôle automatisé du 1er décembre 2026 (Lighthouse mobile) obtient 100/100 en accessibilité, 100/100 en bonnes pratiques et 100/100 en SEO ; il ne remplace pas un audit manuel avec des technologies d’assistance.

## Limites assumées au pré-lancement

- Hébergement GitHub Pages (États-Unis) : politique de confidentialité et mentions légales le précisent.
- Pas d’en-têtes de sécurité personnalisés (HSTS, CSP complète) sur GitHub Pages.
- `robots.txt` et `sitemap.xml` codent l’URL GitHub Pages : les mettre à jour lors de la migration vers le domaine et l’hébergeur européen.
- Decap CMS n’est pas encore branché : les contenus sont édités dans les fichiers Astro.
- Les mentions légales complètes seront publiées avec la structure juridique.
