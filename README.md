# signal-vu-par

Signal Desktop modifié : dans les groupes, la photo de chaque membre s'affiche sous le dernier message qu'il a vu, comme sur Messenger. Rien ne change dans les messages privés.

## Démarrer

```bash
scripts/installer.sh                # télécharge Signal Desktop, applique le patch, compile
scripts/autoriser-bac-a-sable.sh    # une fois, demande le mot de passe sudo
scripts/activer-maj-auto.sh         # une fois, mises à jour automatiques
scripts/ajouter-au-menu.sh          # après la première mise à jour : « Signalz » dans le menu
scripts/lancer.sh
```

Au premier lancement, associer l'appli depuis le téléphone : Signal > Paramètres > Appareils associés. Le Signal habituel reste installé à part, avec son propre profil.

## Limites

- Signal n'envoie l'accusé de lecture qu'à **l'auteur** du message. La position d'une photo vient donc de ce qui est certain : tes messages que la personne a lus, ceux qu'elle a écrits, ceux auxquels elle a réagi, et le dernier message reçu quand elle écrit (très probable, pas certain).
- Les accusés de lecture (et les indicateurs de saisie, pour ce dernier cas) doivent être activés chez toi (Paramètres > Confidentialité) et chez la personne.
- Ordinateur seulement, et toi seul vois les photos.

Projet non officiel, sans lien avec Signal. Le patch dérive de [Signal Desktop](https://github.com/signalapp/Signal-Desktop), sous licence AGPL-3.0.

---

Projet créé depuis [claude-template](https://github.com/JeanMichel-rgb/claude-template) : voir `CLAUDE.md`, `PROTOCOLES.md` et `CHANGELOG.md`.
