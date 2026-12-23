# signalz

Signal modifié, pour PC et Android : dans les groupes, la photo de chaque membre s'affiche sous le dernier message qu'il a vu, comme sur Messenger. Rien ne change dans les messages privés.

Les conversations ouvertes deviennent des onglets, comme dans un navigateur.

## Démarrer

```bash
scripts/installer.sh                # télécharge Signal Desktop, applique le patch, compile
scripts/autoriser-bac-a-sable.sh    # une fois, demande le mot de passe sudo
scripts/activer-maj-auto.sh         # une fois, mises à jour automatiques
scripts/ajouter-au-menu.sh          # après la première mise à jour : « Signalz » dans le menu
scripts/lancer.sh
```

Au premier lancement, associer l'appli depuis le téléphone : Signal > Paramètres > Appareils associés. Le Signal habituel reste installé à part, avec son propre profil.

Onglets : ouvrir une conversation lui crée un onglet au-dessus de la discussion. Ctrl+Tab et Ctrl+Maj+Tab (ou Ctrl+Page suivante / précédente) passent de l'un à l'autre, Ctrl+W ferme l'onglet actif, un clic du milieu ferme celui survolé. On les réorganise en les glissant à la souris, ou avec Ctrl+Maj+Page précédente / suivante pour l'onglet actif. Comme dans un navigateur, ils se partagent la largeur et rétrécissent jusqu'à la seule photo quand ils sont nombreux. Ctrl+T ouvre une fenêtre pour choisir une conversation en tapant son nom (Échap la ferme) ; il remplace la « navigation par section » de Signal, toujours sur Ctrl+F6. Ctrl+Alt+P, ou le clic droit sur un onglet, l'épingle ou le désépingle : les onglets épinglés passent en tête et n'affichent que la photo. Ctrl+Maj+H, ou le bouton à gauche des onglets, masque la liste des conversations. Alt+↑ et Alt+↓ parcourent toujours la liste.

## Android

```bash
scripts/installer-android.sh      # outils et code de Molly, variante libre de Signal Android
scripts/construire-android.sh     # versions/signalz.apk
scripts/deployer-android.sh       # téléphone branché, débogage USB activé
```

L'appli s'installe à côté de Signal. Au premier lancement, l'**associer à un compte existant**, sans y enregistrer son numéro (cela déconnecterait Signal). Toucher une photo affiche le nom. Les onglets sont dans un bandeau sous le titre : le toucher ouvre, la croix ferme l'onglet actif, un appui long puis glisser le déplace, un appui long sans bouger ouvre son menu (épingler, fermer), le « + » ouvre une conversation par son nom, glisser sur le bandeau change d'onglet. La version Android suit la version PC : voir `PROTOCOLES.md`.

Installation et mises à jour : ouvrir la [dernière release](https://github.com/JeanMichel-rgb/signalz/releases/latest) sur le téléphone et installer `signalz.apk` par-dessus l'appli ; les données sont gardées. À faire au moins tous les 90 jours, sinon l'appli expire.

Photo d'une autre personne : sur sa fiche, « Changer la photo (pour moi seulement) » la remplace partout sur cet appareil ; « Remettre la photo d'origine » revient à la sienne. Personne d'autre ne la voit. Sur Android : « Photo (pour moi seulement) ».

Paramètres : une page « Signalz » dans les paramètres de Signal (PC) et de Molly (Android) active ou désactive « Vu par » et les onglets. Sur Android, le changement vaut à partir de la prochaine conversation ouverte.

## Limites

- Signal n'envoie l'accusé de lecture qu'à **l'auteur** du message. La position d'une photo vient donc de ce qui est certain : tes messages que la personne a lus, ceux qu'elle a écrits, ceux auxquels elle a réagi, et le dernier message reçu quand elle écrit (très probable, pas certain).
- Les accusés de lecture (et les indicateurs de saisie, pour ce dernier cas) doivent être activés chez toi (Paramètres > Confidentialité) et chez la personne.
- Toi seul vois les photos.

Projet non officiel, sans lien avec Signal. Les patchs dérivent de [Signal Desktop](https://github.com/signalapp/Signal-Desktop) et de [Molly](https://github.com/mollyim/mollyim-android), sous licence AGPL-3.0.

---

Projet créé depuis [claude-template](https://github.com/JeanMichel-rgb/claude-template) : voir `CLAUDE.md`, `PROTOCOLES.md` et `CHANGELOG.md`.
