# Installation des outils — Stack Flutter + Supabase (Windows)

> Objectif : préparer une machine Windows pour développer un SaaS de discussion
> **Flutter (Dart) + Supabase**, avec chiffrement côté client.
> Durée estimée : 1 h à 2 h selon la connexion.

---

## 0. Récapitulatif des outils

| #   | Outil                         | Rôle                                             | Obligatoire ?        |
| --- | ----------------------------- | ------------------------------------------------ | -------------------- |
| 1   | Git                           | Gestion de versions                              | ✅                    |
| 2   | Flutter SDK                   | Compilateur + commande `flutter` (le **moteur**) | ✅                    |
| 3   | VS Code **ou** Android Studio | Éditeur de code (l'**IDE**) — ton choix          | ✅ (un seul suffit)   |
| 4   | Android Studio + SDK Android  | **Toolchain Android** (SDK + émulateur)          | ✅ dans tous les cas  |
| 5   | Visual Studio 2022 (C++)      | Compiler le desktop Windows                      | ✅ si desktop Windows |
| 6   | Node.js LTS + Supabase CLI    | Gérer Supabase (migrations, local)               | ✅                    |
| 7   | Docker Desktop + WSL2         | Supabase **en local**                            | ⚙️ optionnel         |
| 8   | Chrome / Edge                 | Flutter Web                                      | ⚙️ optionnel         |

> 📌 **Point 3 vs point 4 — c'est l'un ou l'autre SEULEMENT pour l'IDE :**
> Android Studio est à la fois un **IDE** *et* le fournisseur du **SDK Android**.
> - Tu écris ton code dans **VS Code** ou dans **Android Studio** : un seul suffit.
> - Mais **Android Studio doit être installé dans tous les cas** pour le SDK et l'émulateur.
> - Si tu choisis VS Code, tu n'ouvres Android Studio que pour gérer le SDK / créer un émulateur.
>
> ⚠️ **Rappel important** : sous Windows tu peux **générer** les dossiers `ios/` et `macos/`,
> mais tu **ne peux pas compiler** iOS ni macOS. Il faut ton **Mac mini** (ou un runner CI
> GitHub Actions `macos-latest`). Voir section 8.

---

## Prérequis système

- Windows 10 / 11 **64 bits**
- Session administrateur pour certaines installations
- ~10 Go d'espace disque (SDK + IDE + émulateur)
- Virtualisation activée dans le BIOS (Intel VT-x / AMD-V / Hyper-V) pour l'émulateur Android
- PowerShell (ou Terminal Windows)

---

## 1. Git

### Option A — winget (recommandé)
```powershell
winget install -e --id Git.Git
```

### Option B — manuel
Télécharge « Git for Windows » sur https://git-scm.com/download/win puis installe avec les options par défaut.

Vérification :
```powershell
git --version
```

---

## 2. Flutter SDK ⭐ (le compilateur)

> À installer **avant** l'IDE. C'est le SDK qui fournit la commande `flutter`.

1. Télécharge le zip **stable** depuis : https://docs.flutter.dev/get-started/install/windows
2. Dézippe-le dans `C:\src\flutter`
   - ⚠️ Évite `C:\Program Files` (espaces + droits administrateur).
3. Ajoute au PATH utilisateur :

```powershell
[Environment]::SetEnvironmentVariable(
  "Path",
  $env:Path + ";C:\src\flutter\bin",
  "User"
)
```

4. **Ferme et rouvre** PowerShell / Terminal.

Vérification :
```powershell
flutter --version
```

---

## 3. VS Code (l'IDE) + extensions

```powershell
winget install -e --id Microsoft.VisualStudioCode
```

Puis dans VS Code, installe les extensions :
- **Dart** (code Dart + analysis)
- **Flutter** (hot reload, device selector, devtools)

```powershell
code --install-extension dart-code.dart-code
code --install-extension dart-code.flutter
```

> Tu peux aussi coder directement dans Android Studio (plus lourd). C'est ton choix :
> **VS Code ou Android Studio comme éditeur**, mais **Android Studio reste nécessaire à l'étape 4**
> pour fournir le SDK. Et dans tous les cas, **le SDK Flutter de l'étape 2 est obligatoire** :
> l'IDE ne compile pas sans lui.

---

## 4. Android Studio + SDK Android (toolchain Android)

1. Installation :
```powershell
winget install -e --id Google.AndroidStudio
```

2. Au premier lancement :
   - « Standard installation »
   - Installe le **SDK Platform** recommandé (regarde `flutter doctor` pour la version exacte)
   - Installe **Android SDK Build-Tools** et **Android Platform Tools**

3. Accepte les licences Android :
```powershell
flutter doctor --android-licenses
```
(Tape `y` pour tout accepter.)

4. Émulateur (facultatif mais pratique) :
   - Android Studio → **Device Manager** → **Create Device** → Pixel → API récente
   - Active la virtualisation dans le BIOS si l'émulateur rame.

5. **Alternative** : téléphone Android physique en mode développeur + débogage USB.

> Java : Android Studio fournit son propre JDK (JBR). Si `flutter doctor` réclame Java,
> installe **OpenJDK 17** : `winget install -e --id Microsoft.OpenJDK.17`

---

## 5. Visual Studio 2022 — charge « Desktop development with C++ » (toolchain Windows)

Nécessaire pour `flutter build windows`.

1. Installation :
```powershell
winget install -e --id Microsoft.VisualStudio.2022.Community
```

2. Dans le **Visual Studio Installer** → **Modifier** → coche :
   - ☑️ **Desktop development with C++**
   - Applique et ferme.

Vérification : `flutter doctor` doit indiquer « Visual Studio - installed ».

---

## 6. Node.js + Supabase CLI

1. Node.js LTS :
```powershell
winget install -e --id OpenJS.NodeJS.LTS
```

2. Si PowerShell bloque npm :
```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

3. Supabase CLI :
```powershell
npm install -g supabase
supabase --version
```

> Alternative : `scoop install supabase` (si Scoop est installé).

---

## 7. Docker Desktop + WSL2 (pour Supabase en local) — optionnel

Si tu veux faire tourner Supabase chez toi (`supabase start`) :

```powershell
wsl --install
```
→ **Redémarre** la machine.

Puis :
```powershell
winget install -e --id Docker.DockerDesktop
```

Dans Docker Desktop → **Settings → General** → coche **« Use WSL 2 based engine »**.

> Si tu utilises directement le **cloud Supabase**, tu peux sauter cette étape.

---

## 8. Vérification finale

```powershell
flutter doctor -v
```

Attendu (exemple) :
```
[✓] Flutter (Channel stable, 3.x.x)
[✓] Windows Version
[✓] Android toolchain - develop for Android devices
[✓] Visual Studio - develop Windows apps
[✓] VS Code (version x.x)
[!] Android Studio (version x.x)     ← OK si tu utilises VS Code
[✓] Chrome - develop for the web
[✓] Connected device (1 available)
```

⚠️ **iOS / macOS ne seront jamais « ✓ » sous Windows.** C'est normal.
Teste-les sur ton **Mac mini**, ou via GitHub Actions :

```yaml
# .github/workflows/build-macos.yml (extrait)
runs-on: macos-latest
steps:
  - uses: actions/checkout@v4
  - uses: subosito/flutter-action@v2
  - run: flutter build ios --no-codesign
  - run: flutter build macos
```

---

## 9. Premier projet

```powershell
flutter create --platforms=android,windows,web,ios,macos,linux mon_chat
cd mon_chat
flutter pub add supabase_flutter flutter_secure_storage
flutter run -d windows
```

> Sur Windows, `flutter create` **génère** les dossiers `ios/` et `macos/`
> (utile pour que le Mac les récupère via Git), mais ne les compile pas.

### Packages à prévoir pour ton application

| Package | Rôle |
|---|---|
| `supabase_flutter` | Auth anonyme, base, storage, realtime |
| `flutter_secure_storage` | Clé privée (Keychain / Keystore) |
| `libsodium` (FFI) ou `libsignal` | Chiffrement / Double Ratchet |
| `firebase_messaging` | Push sans contenu |
| `flutter_local_notifications` | Notification locale |
| `drift` + `sqlcipher_flutter_libs` | Cache local chiffré / file offline |

```powershell
flutter pub add libsodium firebase_messaging flutter_local_notifications drift sqlcipher_flutter_libs
```

---

## 10. Configurer Supabase

### Option A — Cloud (le plus simple, maintenance minimale)

1. Crée un projet sur https://supabase.com
2. Récupère **Project URL** et **anon key**
3. Dans `lib/main.dart` :

```dart
await Supabase.initialize(
  url: 'https://TON_PROJECT.supabase.co',
  anonKey: 'TA_CLE_ANON',
);
```

4. Depuis ton PC :
```powershell
supabase login
supabase link --project-ref TON_PROJECT_REF
supabase db push
```

### Option B — Local (Docker requis)

```powershell
supabase init
supabase start
```
→ Studio : http://localhost:54323

---

## 11. Dépannage rapide

| Problème | Solution |
|---|---|
| `flutter : command not found` | PATH mal ajouté → redémarre le terminal, vérifie `echo $env:Path` |
| `cmdlet npm inaccessible` | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` |
| Android licenses non acceptées | `flutter doctor --android-licenses` |
| « Visual Studio missing » | Relance Visual Studio Installer → coche **Desktop development with C++** |
| Émulateur lent / noir | Active la virtualisation dans le BIOS |
| Docker ne démarre pas | `wsl --install` + redémarrage |
| `supabase start` échoue | Vérifie les ports 54321-54329 libres |

---

## 12. Matrice de build (récapitulatif)

| Plateforme | Où compiler |
|---|---|
| Android | ✅ Windows |
| Windows desktop | ✅ Windows |
| Web | ✅ Windows |
| iOS | ✅ Mac mini / CI macOS |
| macOS | ✅ Mac mini / CI macOS |
| Linux desktop | ✅ CI Ubuntu (`ubuntu-latest`) |

---

## Checklist du jour J

- [ ] Git installé
- [ ] Flutter SDK dans `C:\src\flutter` + PATH
- [ ] VS Code + extensions Dart/Flutter
- [ ] Android Studio + SDK + licences acceptées
- [ ] Visual Studio 2022 + C++ workload
- [ ] Node.js + Supabase CLI
- [ ] (Optionnel) Docker + WSL2
- [ ] `flutter doctor -v` ✓
- [ ] `flutter create` + `flutter run -d windows` OK
- [ ] Projet Supabase créé (cloud ou local)

---

*Fichier préparé pour la session de installation. Prochaine étape : schéma Supabase + POC chiffrement Dart.*
