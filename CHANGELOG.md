# CHANGELOG — état du projet signalz

Ce fichier résume **où en est le projet** : ce qui existe, ce qui a été fait version par version, les choix techniques et leurs raisons, les pièges rencontrés (essayé, raté, corrigé) et ce qui reste incertain. Il sert à reprendre le projet sans relire tout l'historique git.

**À tenir à jour** : à chaque release (étape de `PROTOCOLES.md`), et dès qu'un choix, un piège ou une incertitude apparaît, dans le même commit que le changement.

Dernière mise à jour : 23/12/2026, version **0.8.1** (Signal Desktop 8.39.3, Molly 8.37.3-2).

---

## 1. Le projet aujourd'hui

**Demande de départ** : un « add-on » Signal pour que la photo de profil de chaque personne, dans chaque discussion sauf les MP, apparaisse à côté du dernier message vu.

**Ce qui existait** : Signal n'a pas de système d'extensions. Rien trouvé de tout fait lors d'une recherche rapide ; signal-themer et signal-theme-injector ne changent que le CSS. D'où un patch de Signal Desktop.

**Ce que ça fait** : dans un groupe, chaque membre a une petite photo, à droite sous le message chargé le plus récent dont on est sûr qu'il l'a vu :

1. un de mes messages qu'il a lu (accusé « lu » ou « vu ») ;
2. un message qu'il a envoyé ;
3. un message auquel il a réagi ;
4. le message le plus récent quand il a lu un de mes messages, ou quand il a commencé à écrire, même sans rien envoyer (très probable, pas certain). Pour la saisie, il faut les indicateurs activés des deux côtés et l'appli ouverte à ce moment-là.

Au survol d'une photo : le nom de la personne. Au-delà de 12 photos sur un message : « +N », et les autres noms au survol.

**Onglets** : chaque conversation ouverte a un onglet, comme dans un navigateur, gardé au redémarrage. Sur PC, barre au-dessus de la discussion ; Ctrl+Tab / Ctrl+Maj+Tab, Ctrl+W, clic du milieu ; Ctrl+Maj+H masque la liste. Sur Android, bandeau sous le titre : toucher, croix, glisser sur le bandeau. Réorganisables : glisser-déposer et Ctrl+Maj+Page précédente / suivante sur PC, appui long puis glisser sur Android. Tailles comme dans un navigateur : largeur partagée, maximum, jusqu'à la seule photo ; l'onglet actif garde son nom et sa croix. Épinglables (Ctrl+Alt+P ou clic droit sur PC, menu de l'appui long sur Android) : en tête, photo seule. Ctrl+T sur PC, « + » sur Android : choisir une conversation par son nom.

**Photo d'une autre personne** : depuis sa fiche, « Changer la photo (pour moi seulement) » et « Remettre la photo d'origine » (Android : une ligne « Photo (pour moi seulement) »). Elle remplace la sienne partout, même si la personne en change. Réglée appareil par appareil, jamais envoyée.

**Paramètres Signalz** : page « Signalz » dans les paramètres, sur PC et Android, avec deux interrupteurs : « Vu par » et onglets (activés par défaut, réglés appareil par appareil).

**Mises à jour Android** : chaque jour, le PC reconstruit et publie l'APK si Molly a changé. Il s'installe à la main sur le téléphone, depuis la dernière release.

## 2. Historique

| Version | Date | Changements |
|---|---|---|
| 0.1.0 | 16/12/2026 | Création du projet à partir de `claude-template`. Photos « vu par » dans les groupes, sur Signal Desktop 8.38.0. |
| 0.2.0 | 16/12/2026 | Mises à jour automatiques, testées avant bascule. Patch réduit (12 lignes dans le code existant de Signal). |
| 0.3.0 | 16/12/2026 | Icône en bulle noire sur fond blanc (dessin et taille du Signal officiel), entrée dans le menu des applications. |
| 0.4.0 | 16/12/2026 | Indicateurs de saisie : quelqu'un qui écrit est placé au dernier message reçu. `RECONSTRUIRE=1` pour refaire la version actuelle. Appli renommée « Signalz ». |
| À sortir | 23/12/2026 | Icône Android identique à celle du PC : bulle noire pleine, fond blanc, contour noir. |
| 0.8.1 | 23/12/2026 | Retire d'Android la recherche de mises à jour depuis l'appli, son menu et l'autorisation d'installer des applis. |
| 0.8.0 | 23/12/2026 | Changer la photo de quelqu'un d'autre, pour soi seulement (PC et Android). Photo à côté de chaque nom dans la fenêtre « + » d'Android, agrandie dans celle de Ctrl+T. Quand on glisse un onglet, les autres lui font de la place en direct. Ancien nom du projet remplacé partout par « signalz ». |
| 0.7.0 | 22/12/2026 | Passage à Signal Desktop 8.39.3. Onglets réorganisables, épinglables, tailles comme dans un navigateur ; Ctrl+T (PC) et « + » (Android) pour ouvrir une conversation par son nom. Page de paramètres Signalz. L'heure d'un accusé de lecture compte : qui lit un de mes messages a aussi vu ceux arrivés avant. Mises à jour automatiques sur Android. Dépôt rendu public. Corrigé sur Android : les photos « vu par » restaient des lettres. |
| 0.6.0 | 22/12/2026 | Onglets de conversations sur PC et Android ; liste masquable sur PC. Règles communes rangées dans `regles/`. |
| 0.5.0 | 21/12/2026 | Nom de la personne au survol de sa photo. Version Android (Molly 8.37.3-2), accordée au PC par des règles communes. Dépôt renommé `signalz`. Test de saisie rendu stable. |

## 3. Choix techniques

- **Patch + scripts, sans le code de Signal dans le dépôt** — **pourquoi** : dépôt léger, et le patch se réapplique sur une nouvelle version.
- **Heure de lecture traitée comme l'heure de saisie** : la plus récente des deux dit quand la personne avait le groupe ouvert. C'est l'heure de l'accusé (`updatedAt` sur PC, `timestamp` de `group_receipts` sur Android), prise sur l'horloge du lecteur, et gardée seulement quand le statut progresse. Ni l'heure d'un « vu » (un média s'ouvre aussi depuis la galerie), ni celle d'une version modifiée — **pourquoi** : ne pas placer quelqu'un sur un message qu'il n'avait pas sous les yeux. Sur Android, tous les accusés chargés sont donc lus, et plus seulement jusqu'à ce que tout le monde soit placé.
- **Code dans des fichiers à part** ; trois fichiers de Signal sont modifiés, de quelques lignes (`TimelineItem.preload.tsx`, `conversations.preload.ts`, `StorageKeys.std.ts`) — **pourquoi** : moins de conflits aux mises à jour.
- **Profil séparé `Signal-signalz`**, associé comme un nouvel appareil — **pourquoi** : ne pas toucher au Signal installé (snap) ni à sa base.
- **Photos masquées tant que les messages les plus récents ne sont pas chargés** — **pourquoi** : sinon elles s'afficheraient trop haut.
- **Texte « Lu par » repris de Signal** (`icu:MessageDetailsHeader--Read`) — **pourquoi** : déjà traduit.
- **Mises à jour faites par nos scripts** (minuterie quotidienne) et non par Signal, dont le système est coupé — **pourquoi** : la version officielle n'a pas le patch.
- **Icônes recolorées à la compilation** (`scripts/icones.py`), hors du patch — **pourquoi** : pas de conflit si Signal change son logo, et une icône ratée ne bloque pas une mise à jour. `--dev` garde donc l'icône bleue.
- **Icône Android : la même que sur PC**, redessinée en vectoriel dans les trois `ic_launcher_*.xml` à partir du logo officiel (`build/icons/mac/AppIcon.icon/Assets/logo.svg`), contour noir compris — **limite** : le téléphone découpe l'icône à sa forme ; si ce n'est pas un rond, le cercle noir reste visible à l'intérieur.
- **Heure de saisie gardée dans la base chiffrée de Signal** (`seenByTypingAt`) — **pourquoi** : Signal l'oublie après quelques secondes, et `localStorage` serait en clair. Un de mes messages ne compte que s'il a été distribué à la personne.
- **« signalz » partout** : dépôt, dossier, profil, minuteries `signalz-maj`, `signalz.desktop`, patch PC `patches/signalz.patch` — **pourquoi** : demande de l'auteur (22/12/2026). « Vu par » ne désigne plus que l'option (`regles/vu-par.json`, textes). Seul le nom interne « Signal » reste, la clé de chiffrement du profil peut en dépendre.
- **Android : pas de mise à jour depuis l'appli** (variante `store` de Molly) — **pourquoi** : la 0.7.0 et la 0.8.0 utilisaient le système intégré de Molly (variante `website`). Sur le téléphone, « Rechercher des mises à jour » ne donnait rien ; cause non cherchée jusqu'au bout, l'auteur a préféré l'installation à la main. L'APK publié et son index étaient corrects.
- **Dépôt public** (22/12/2026, choix de l'auteur) — **pourquoi** : le téléphone télécharge l'APK sans jeton d'accès, et l'AGPL demande de fournir le code avec l'APK. Historique vérifié avant : ni secret ni donnée personnelle.
- **Numéro interne de l'APK** (`versionCode`) : celui de Molly, ou un de plus que le dernier publié — **pourquoi** : tous nos APK portaient le même, impossible de savoir lequel était installé ni de proposer une mise à jour.
- **Android : base Molly, et non Signal** — **pourquoi** : elle s'installe à côté du Signal officiel et s'associe comme un appareil de plus ; le compte principal n'est pas touché.
- **Android : photos dessinées comme une décoration de liste**, comme les en-têtes de date — **pourquoi** : aucune des nombreuses mises en page de messages à modifier ; 8 lignes ajoutées dans le code existant. Au toucher, le nom s'affiche (pas de survol sur un téléphone).
- **PC et Android liés par des règles testées des deux côtés et un blocage du commit**, pas par du code partagé — **pourquoi** : TypeScript et Kotlin ; embarquer un moteur JavaScript dans l'appli n'aurait partagé que le calcul, pas l'affichage.
- **Onglets : Ctrl+Tab repris à Signal**, qui s'en servait pour la conversation suivante de la liste — **pourquoi** : c'est le raccourci des navigateurs ; Alt+↑/↓ fait toujours ce travail. Écoute en phase de capture, avant les raccourcis de Signal. Le guide des raccourcis de Signal n'est pas corrigé.
- **Onglets ajoutés quand la conversation affichée change**, et non à chaque rendu — **pourquoi** : sinon fermer l'onglet actif le rouvrirait aussitôt.
- **Android : glisser sur le bandeau, pas sur les messages** — **pourquoi** : glisser un message vers la droite sert déjà à y répondre. Le bandeau ne défile pas au doigt ; il se cale sur l'onglet actif.
- **Onglets dimensionnés comme dans un navigateur** — **pourquoi** : demande explicite. PC : `flex 0 1 15rem`, photo seule sous 5,5rem, croix des onglets inactifs masquée sous 7,5rem, molette pour défiler ; en fermant à la souris, les autres gardent leur largeur tant que la souris reste sur la barre (comme Chrome). Android : même part pour tous, l'actif a en plus la place de sa croix, 160 dp au plus, 44 dp au moins.
- **Épinglage comme dans un navigateur** — **pourquoi** : demande explicite. Les épinglés restent en tête, photo seule, sans croix, et ne sortent pas de leur groupe quand on les déplace (règles communes). Ctrl+W et le clic du milieu les ferment quand même (Chrome ferme aussi un onglet épinglé avec Ctrl+W). « Pin tab » et non « Pin chat » : Signal épingle déjà des conversations dans la liste, c'est autre chose.
- **Ctrl+Alt+P pour épingler** — **pourquoi** : choix de l'auteur ; Ctrl+Maj+P est pris par Signal (retirer les pièces jointes du brouillon).
- **Ctrl+T repris à Signal** (« naviguer par section », qui reste sur Ctrl+F6) — **pourquoi** : demande explicite, c'est le raccourci « nouvel onglet » des navigateurs. Les conversations récentes d'abord, puis les contacts, filtrées par nom.
- **Paramètres : une page « Signalz » à part, deux interrupteurs** — **pourquoi** : choix de l'auteur. PC : clés `signalzSeenByEnabled` / `signalzTabsEnabled`, gardées à la déliaison comme les réglages de Signal. Android : nouvelle route `AppSettingsRoute.Signalz`, branchée dans les deux navigations des paramètres de Molly (graphe et Nav3, choisies par `RemoteConfig.useAppSettingsNavigation`). Sur Android, le réglage vaut à la prochaine conversation ouverte.
- **Textes PC placés après `icu:unpinConversation`**, pas en fin de fichier — **pourquoi** : Signal ajoute ses nouveautés en fin de fichier, le patch y entrerait en conflit à chaque version. Anglais et français ; les autres langues retombent sur l'anglais.
- **Android : l'appui long déplace un onglet au lieu de le fermer** — **pourquoi** : c'est le geste de Chrome mobile pour réorganiser. Pour fermer un autre onglet, on l'ouvre puis on touche sa croix. TalkBack : actions « Move left / Move right ».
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
- **Dossier du projet renommé** : `pnpm` refuse ensuite de lancer quoi que ce soit dans `Signal-Desktop/` (« patchedDependencies setting has changed »). Relancer `pnpm install --frozen-lockfile`, sans `CI=true`, qui change un autre réglage. Les versions de `versions/` ne sont pas touchées.
- **Styles Tailwind non régénérés par `tester.sh`** : une classe utilisée nulle part ailleurs dans Signal n'existe qu'après `build:styles:prod`. Les tests de la copie de travail montraient donc des onglets écrasés ; les vraies mises à jour, elles, régénèrent tout. `tester.sh` régénère maintenant les styles.
- **Ctrl+T : le champ de recherche perdait parfois le focus** quand on rouvrait la fenêtre juste après Échap (la fermeture de la précédente rend le focus à la page). Le champ reprend le focus une image plus tard, et une lettre tapée ailleurs y est renvoyée.
- **`@container` empêche un élément de prendre la largeur de son contenu** : les onglets épinglés (largeur libre) s'écrasaient. Réservé aux onglets non épinglés.
- **Android : la liste des conversations récentes ignore celles sans message** : la fenêtre « + » y ajoute donc les contacts.
- **Android, photos « vu par » remplacées par des lettres** (vu avec un vrai compte) : une photo déjà en mémoire arrive pendant l'appel à Glide, et `getOrPut` rangeait ensuite les initiales par-dessus. Ranger les initiales **avant** de charger. Les faux contacts des tests n'avaient pas de photo : un test rouvre maintenant la conversation avec une photo.
- **Android, notifications « Molly : Nouveau message »** : réglage par défaut de Molly, qui cache nom et contenu ; à changer dans Paramètres > Notifications.
- **Test Android de la fenêtre « + »** : un appui de trop sur Retour quittait la conversation. Attendre la fermeture avant d'appuyer à nouveau.
- **Test de saisie qui échouait parfois** : Signal rejette un message de saisie dont l'heure diffère de celle de l'enveloppe, même d'1 ms. Utiliser une seule valeur de `Date.now()`.

## 5. Incertitudes / à faire

- **Glisser un onglet** : pendant le geste, seul l'affichage change (PC : `order` en CSS, Android : décalage des vues) ; l'ordre n'est enregistré qu'au lâcher. Lâché hors de la barre sur PC, l'onglet revient à sa place. Piège de test : Playwright n'envoie pas de `dragover` quand un mouvement entre dans un autre élément, une vraie souris si.
- **Photo choisie pour quelqu'un** : gardée à part, l'originale reste intacte. PC : `ts/util/localPhotos.dom.ts`, dans la base chiffrée du profil (réglage `signalzPhotos`, image de 400 px), plutôt qu'un fichier que le nettoyage de Signal prendrait pour un orphelin. Android : `contacts/avatars/LocalPhotos.kt`, fichiers chiffrés dans leur propre dossier, hors de celui des photos de Signal, que ses sauvegardes et sa synchronisation lisent. Sans adresse (`getUri` nul), elle ne part pas avec un contact partagé. **Pas dans les sauvegardes Android** : à remettre après un changement de téléphone.
- Fonctionne avec un vrai compte (16/12/2026). Grand groupe : pas vérifié (fluidité, défilement).
- Mise à jour essayée de 8.37.0 vers 8.38.0, pas encore vers une version sortie après le patch.
- Une compilation **expire environ 90 jours** après la date de la version de Signal, et Signal peut refuser plus tôt une version trop ancienne : si les mises à jour échouent longtemps, adapter le patch.
- Heure de lecture : « très probable », pas certain. Avec beaucoup de non-lus, la personne a pu lire mon message en haut sans descendre jusqu'aux suivants. Un décalage d'horloge entre son téléphone et le mien peut aussi compter un message arrivé juste après.
- Une personne dont le dernier message vu n'est pas encore chargé n'apparaît qu'en remontant dans la discussion.
- Android : utilisé avec un vrai compte sur un vrai téléphone depuis le 22/12/2026 ; tests automatiques dans un faux groupe sur émulateur. Pas de lecture par TalkBack des photos.
- Android : la publication de nuit n'a encore jamais tourné avec une vraie nouvelle version de Molly (essai à blanc réussi le 23/12/2026). Sans installation à la main, l'APK du téléphone expire au bout d'environ 90 jours.
- Test des photos : l'étape de saisie a échoué une fois sur la 8.39.3 (22/12/2026), puis a réussi 7 fois de suite ; second échec le même jour, juste après des compilations, puis 10 réussites au repos et 12 avec le processeur saturé. Cause non trouvée ; si cela revient, une mise à jour nocturne peut échouer pour rien et sera retentée la nuit suivante.
