## Impératif (demandé par l'auteur le 21/12/2026)

- **Se remettre en question** : avant chaque décision et chaque affirmation, la remettre en question (la vérifier,
  chercher ce qui pourrait la contredire, dire son degré de certitude) pour limiter au maximum les erreurs.
- **Avis honnête, pas complaisant** : ne pas brosser l'auteur dans le sens du poil. Quand il se trompe, le lui dire
  clairement et expliquer pourquoi : un avis honnête vaut mieux qu'un avis qui le conforte dans son erreur.

# CLAUDE.md — signal-vu-par

Consignes pour Claude Code sur ce dépôt. Répondre et écrire en **français**.

## Le projet

Signal Desktop modifié, pour un usage personnel : dans les groupes (pas les MP), la photo de chaque membre s'affiche sous le dernier message qu'il a vu. Contexte, limites et pièges : `CHANGELOG.md`.

| Morceau | Où | Rôle |
|---|---|---|
| Patch | `patches/vu-par.patch` | Toute la modification, tests compris (généré, ne pas éditer à la main) |
| Scripts | `scripts/` | Installer, tester, lancer, exporter le patch |
| Version | `VERSION_SIGNAL` | Version de Signal Desktop visée |
| Code de Signal | `Signal-Desktop/` | Copie de travail ignorée par git : on modifie ici, puis `scripts/exporter-patch.sh` |
| Versions utilisées | `versions/` | Compilées par la mise à jour automatique, `actuelle` = celle lancée (ignoré par git) |
| Outils | `outils/` | Node et pnpm exigés par Signal, bac à sable autorisé (ignoré par git) |

Dans `Signal-Desktop/` : calcul dans `ts/util/seenBy.std.ts`, sélecteur dans `ts/state/selectors/seenBy.dom.ts`, affichage dans `ts/state/smart/SeenByAvatars.dom.tsx`, branché dans `ts/state/smart/TimelineItem.preload.tsx`. Heures de saisie : `ts/util/seenByTyping.dom.ts`, appelé par `ts/models/conversations.preload.ts`.

## Fichiers à lire et tenir à jour

- **`PROTOCOLES.md`** : marches à suivre (build, tests, release, déploiement) et raccourcis. Le suivre à la lettre ; le corriger dans le même commit dès qu'une étape change.
- **`CHANGELOG.md`** : état du projet (fonctions, historique, choix, pièges, incertitudes). Le mettre à jour dans le même commit qu'un changement notable, un choix technique, un piège ou une incertitude.

## Commandes

```bash
# Installer
scripts/installer.sh
# Tester
scripts/tester.sh
# Lancer (--dev : copie de travail Signal-Desktop/)
scripts/lancer.sh
# Mettre à jour maintenant (sinon automatique, chaque jour)
scripts/mettre-a-jour.sh
# Enregistrer les modifications de Signal-Desktop/
scripts/exporter-patch.sh
```

## Règles

- Lancer les tests avant de committer ; ne pas committer si ça casse.
- `sudo` : toujours `sudo -A` (fenêtre de mot de passe), jamais `sudo` seul ni de mot de passe en clair ; scripts et ssh : voir « sudo » dans `PROTOCOLES.md`.
- Ne jamais committer de secrets (clés, `.env`, keystores, jetons) : vérifier `.gitignore`.
- Commits courts en français, à l'impératif (« Ajoute… », « Corrige… »).
- Ne pas pousser ni publier sans qu'on le demande (sauf raccourcis de `PROTOCOLES.md`).
- Après toute modification dans `Signal-Desktop/` : `scripts/exporter-patch.sh`, sinon elle n'est pas dans le dépôt.
- Ne jamais lancer l'appli avec un vrai compte sans bac à sable (`--no-sandbox`).
