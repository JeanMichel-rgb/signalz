# CHANGELOG — état du projet signalz

Ce fichier résume **où en est le projet** : ce qui existe, ce qui a été fait version par version, les choix techniques et leurs raisons, les pièges rencontrés (essayé, raté, corrigé) et ce qui reste incertain. Il sert à reprendre le projet sans relire tout l'historique git.

**À tenir à jour** : à chaque release (étape de `PROTOCOLES.md`), et dès qu'un choix, un piège ou une incertitude apparaît, dans le même commit que le changement.

Dernière mise à jour : 22/12/2026, version **0.6.0** (Signal Desktop 8.39.3, Molly 8.37.3-2).

---

## 1. Le projet aujourd'hui

**Demande de départ** : un « add-on » Signal pour que la photo de profil de chaque personne, dans chaque discussion sauf les MP, apparaisse à côté du dernier message vu.

**Ce qui existait** : Signal n'a pas de système d'extensions. Rien trouvé de tout fait lors d'une recherche rapide ; signal-themer et signal-theme-injector ne changent que le CSS. D'où un patch de Signal Desktop.

**Ce que ça fait** : dans un groupe, chaque membre a une petite photo, à droite sous le message chargé le plus récent dont on est sûr qu'il l'a vu :

1. un de mes messages qu'il a lu (accusé « lu » ou « vu ») ;
2. un message qu'il a envoyé ;
3. un message auquel il a réagi ;
4. le message le plus récent quand il a commencé à écrire, même sans rien envoyer (très probable, pas certain). Il faut les indicateurs de saisie activés des deux côtés et l'appli ouverte à ce moment-là.

Au survol d'une photo : le nom de la personne. Au-delà de 12 photos sur un message : « +N », et les autres noms au survol.

**Onglets** : chaque conversation ouverte a un onglet, comme dans un navigateur, gardé au redémarrage. Sur PC, barre au-dessus de la discussion ; Ctrl+Tab / Ctrl+Maj+Tab, Ctrl+W, clic du milieu ; Ctrl+Maj+H masque la liste. Sur Android, bandeau sous le titre : toucher, croix ou appui long, glisser sur le bandeau.

## 2. Historique

| Version | Date | Changements |
|---|---|---|
| 0.1.0 | 16/12/2026 | Création du projet à partir de `claude-template`. Photos « vu par » dans les groupes, sur Signal Desktop 8.38.0. |
| 0.2.0 | 16/12/2026 | Mises à jour automatiques, testées avant bascule. Patch réduit (12 lignes dans le code existant de Signal). |
| 0.3.0 | 16/12/2026 | Icône en bulle noire sur fond blanc (dessin et taille du Signal officiel), entrée « Signal vu par » dans le menu des applications. |
| 0.4.0 | 16/12/2026 | Indicateurs de saisie : quelqu'un qui écrit est placé au dernier message reçu. `RECONSTRUIRE=1` pour refaire la version actuelle. Appli renommée « Signalz ». |
| À sortir | 22/12/2026 | Passage à Signal Desktop 8.39.3. |
| 0.6.0 | 22/12/2026 | Onglets de conversations sur PC et Android ; liste masquable sur PC. Règles communes rangées dans `regles/`. |
| 0.5.0 | 21/12/2026 | Nom de la personne au survol de sa photo. Version Android (Molly 8.37.3-2), accordée au PC par des règles communes. Dépôt renommé `signalz`. Test de saisie rendu stable. |

## 3. Choix techniques

- **Patch + scripts, sans le code de Signal dans le dépôt** — **pourquoi** : dépôt léger, et le patch se réapplique sur une nouvelle version.
- **Code dans des fichiers à part** ; trois fichiers de Signal sont modifiés, de quelques lignes (`TimelineItem.preload.tsx`, `conversations.preload.ts`, `StorageKeys.std.ts`) — **pourquoi** : moins de conflits aux mises à jour.
- **Profil séparé `Signal-vu-par`**, associé comme un nouvel appareil — **pourquoi** : ne pas toucher au Signal installé (snap) ni à sa base.
- **Photos masquées tant que les messages les plus récents ne sont pas chargés** — **pourquoi** : sinon elles s'afficheraient trop haut.
- **Texte « Lu par » repris de Signal** (`icu:MessageDetailsHeader--Read`) — **pourquoi** : déjà traduit.
- **Mises à jour faites par nos scripts** (minuterie quotidienne) et non par Signal, dont le système est coupé — **pourquoi** : la version officielle n'a pas le patch.
- **Icônes recolorées à la compilation** (`scripts/icones.py`), hors du patch — **pourquoi** : pas de conflit si Signal change son logo, et une icône ratée ne bloque pas une mise à jour. `--dev` garde donc l'icône bleue.
- **Heure de saisie gardée dans la base chiffrée de Signal** (`seenByTypingAt`) — **pourquoi** : Signal l'oublie après quelques secondes, et `localStorage` serait en clair. Un de mes messages ne compte que s'il a été distribué à la personne.
- **« Signalz » est le nom du dépôt et le nom affiché** (menu, dock, notifications de mise à jour) ; profil, unités systemd `signal-vu-par-maj` et `signal-vu-par.desktop` gardent l'ancien nom, tout comme le nom interne « Signal » — **pourquoi** : le profil associé et sa clé de chiffrement peuvent en dépendre.
- **Android : base Molly, et non Signal** — **pourquoi** : elle s'installe à côté du Signal officiel et s'associe comme un appareil de plus ; le compte principal n'est pas touché.
- **Android : photos dessinées comme une décoration de liste**, comme les en-têtes de date — **pourquoi** : aucune des nombreuses mises en page de messages à modifier ; 8 lignes ajoutées dans le code existant. Au toucher, le nom s'affiche (pas de survol sur un téléphone).
- **PC et Android liés par des règles testées des deux côtés et un blocage du commit**, pas par du code partagé — **pourquoi** : TypeScript et Kotlin ; embarquer un moteur JavaScript dans l'appli n'aurait partagé que le calcul, pas l'affichage.
- **Onglets : Ctrl+Tab repris à Signal**, qui s'en servait pour la conversation suivante de la liste — **pourquoi** : c'est le raccourci des navigateurs ; Alt+↑/↓ fait toujours ce travail. Écoute en phase de capture, avant les raccourcis de Signal. Le guide des raccourcis de Signal n'est pas corrigé.
- **Onglets ajoutés quand la conversation affichée change**, et non à chaque rendu — **pourquoi** : sinon fermer l'onglet actif le rouvrirait aussitôt.
- **Android : glisser sur le bandeau, pas sur les messages** — **pourquoi** : glisser un message vers la droite sert déjà à y répondre. Le bandeau ne défile pas au doigt ; il se cale sur l'onglet actif.
- **Android : changer d'onglet remplace la conversation affichée** — **pourquoi** : Molly traite une conversation comme une racine de navigation ; le bouton retour ramène à la liste, sans repasser par chaque onglet.
- **Android : pas de liste à masquer ni de point « non lu »** — **pourquoi** : sur téléphone la liste est un autre écran ; le point demanderait de suivre les messages de chaque onglet.

## 4. Pièges rencontrés

- Accusés de lecture désactivés sur le compte : Signal **jette** ceux qu'il reçoit, aucune photo ne vient des lectures.
- `isRead()` de Signal renvoie vrai aussi pour `Skipped` (non envoyé) : comparer à `Read` et `Viewed`.
- Modifier un message remet ses accusés à zéro : on regarde aussi `editHistory`.
- Signal exige des versions exactes de Node et pnpm (`EBADDEVENGINES`) : installées dans `outils/`.
- Ubuntu bloque le bac à sable d'Electron (`FATAL: setuid_sandbox_host`) : `chrome-sandbox` doit appartenir à root en mode 4755. Ne pas lancer avec `--no-sandbox` hors des tests.
- En `NODE_ENV=production`, Signal efface `NODE_CONFIG` et retombe sur `~/.config/Signal` : le profil séparé est écrit dans `config/local-production.json` par `scripts/lancer.sh`.
- `commande | tail` cache le code d'erreur : utiliser `set -o pipefail`.

- Electron se télécharge à la première utilisation seulement : `construire.sh` force le téléchargement.
- Electron préfère le `chrome-sandbox` livré à côté de lui à `CHROME_DEVEL_SANDBOX` : `lancer.sh` l'écarte.
- `--no-sandbox` apparaît sur le processus d'affichage même en lancement normal : c'est Signal qui le demande (`sandbox: false`), pas nous.
- Le fichier de préparation des tests de Signal change de nom selon les versions : lu dans `package.json`.
- Les annonces de Signal peuvent couvrir la liste des discussions pendant les tests : clics envoyés directement à l'élément.
- Sous GNOME/Wayland, l'icône vient du fichier `.desktop` dont le nom correspond à `desktopName` (`package.json`), pas de la fenêtre.
- Avec son propre `.desktop`, l'appli prend au Signal officiel les liens `sgnl://` au lancement : `construire.sh` retire ces appels (un faux `xdg-settings` ne suffit pas, Electron passe par GIO).
- `images/signal-logo-desktop-linux.png` n'a ni le dessin ni la taille de l'icône officielle : partir de `build/icons/png/512x512.png`. GNOME garde les images en mémoire : changer le nom du fichier quand l'icône change.
- Impossible de savoir qui a vu une réaction : Signal ne le signale qu'aux propres appareils du lecteur.
- **Infobulles de photos voisines** : Radix garde l'ancienne ouverte tant que la souris peut aller vers elle, donc le mauvais nom restait affiché. D'où `disableHoverableContent` dans `SeenByAvatars`.
- **Android, mémoire** : Molly demande 12 Go à Gradle, de quoi bloquer le PC. Limité dans `commun.sh` ; ne pas faire tourner l'émulateur pendant une compilation.
- **Android, tests sur émulateur de Molly** : cassés à l'origine. `test-affichage.gradle` écarte ceux qui ne compilent pas, et le patch répare leur lanceur. Captures noires : protection d'écran active par défaut.
- **Android, pastilles sans initiales** : le dessin des initiales ignore la position demandée ; déplacer le canevas.
- **Signal 8.39 : composants `axo` déplacés dans le paquet `@signalapp/axo`** (`'@signalapp/axo/tw'` au lieu de `'../../axo/tw.dom.tsx'`). C'est ce qui faisait échouer la mise à jour automatique chaque nuit depuis le 18/12/2026 (`build:rolldown:prod`). Le lanceur `mocha-separator` est passé de `.mjs` à `.mts` : `tester.sh` lit maintenant son nom dans `package.json`.
- **Test de saisie qui échouait parfois** : Signal rejette un message de saisie dont l'heure diffère de celle de l'enveloppe, même d'1 ms. Utiliser une seule valeur de `Date.now()`.

## 5. Incertitudes / à faire

- Fonctionne avec un vrai compte (16/12/2026). Grand groupe : pas vérifié (fluidité, défilement).
- Mise à jour essayée de 8.37.0 vers 8.38.0, pas encore vers une version sortie après le patch.
- Une compilation **expire environ 90 jours** après la date de la version de Signal, et Signal peut refuser plus tôt une version trop ancienne : si les mises à jour échouent longtemps, adapter le patch.
- Une personne dont le dernier message vu n'est pas encore chargé n'apparaît qu'en remontant dans la discussion.
- Android : testé dans un faux groupe sur émulateur, **pas encore avec un vrai compte ni sur un vrai téléphone**. Pas de lecture par TalkBack des photos.
- Android : pas de mise à jour automatique ; recompiler au moins tous les 90 jours (voir `PROTOCOLES.md`).
- Test des photos : l'étape de saisie a échoué une fois sur la 8.39.3 (22/12/2026), puis a réussi 7 fois de suite. Cause non trouvée ; si cela revient, une mise à jour nocturne peut échouer pour rien et sera retentée la nuit suivante.
