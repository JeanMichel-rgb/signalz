## Impératif (demandé par l'auteur le 21/12/2026)

- **Se remettre en question** : avant chaque décision et chaque affirmation, la remettre en question (la vérifier,
  chercher ce qui pourrait la contredire, dire son degré de certitude) pour limiter au maximum les erreurs.
- **Avis honnête, pas complaisant** : ne pas brosser l'auteur dans le sens du poil. Quand il se trompe, le lui dire
  clairement et expliquer pourquoi : un avis honnête vaut mieux qu'un avis qui le conforte dans son erreur.

# CLAUDE.md — signalz

Consignes pour Claude Code sur ce dépôt. Répondre et écrire en **français**.

## Le projet

Signal modifié pour PC et Android, pour un usage personnel : dans les groupes (pas les MP), la photo de chaque membre s'affiche sous le dernier message qu'il a vu. Contexte, limites et pièges : `CHANGELOG.md`.

| Morceau | Où | Rôle |
|---|---|---|
| Patch PC | `patches/signalz.patch` | Toute la modification, tests compris (généré, ne pas éditer à la main) |
| Patch Android | `patches/android.patch` | Pareil pour Molly, variante libre de Signal Android (généré) |
| Règles communes | `regles/` | Cas que les deux versions doivent réussir : « qui a vu quoi » (`vu-par.json`), onglets (`onglets.json`) |
| Accord | `ACCORD` | État du PC que la version Android a suivi (écrit par `scripts/accorder.sh`) |
| Scripts | `scripts/` | Installer, tester, lancer, exporter le patch |
| Versions | `VERSION_SIGNAL`, `VERSION_MOLLY` | Versions de Signal Desktop et de Molly visées |
| Code de Signal | `Signal-Desktop/` | Copie de travail ignorée par git : on modifie ici, puis `scripts/exporter-patch.sh` |
| Code de Molly | `Molly/` | Pareil pour Android |
| Versions utilisées | `versions/` | Compilées par la mise à jour automatique, `actuelle` = celle lancée (ignoré par git) |
| Outils | `outils/` | Node et pnpm exigés par Signal, bac à sable autorisé (ignoré par git) |

Dans `Signal-Desktop/` : calcul dans `ts/util/seenBy.std.ts`, sélecteur dans `ts/state/selectors/seenBy.dom.ts`, affichage dans `ts/state/smart/SeenByAvatars.dom.tsx`, branché dans `ts/state/smart/TimelineItem.preload.tsx`. Heures de saisie : `ts/util/seenByTyping.dom.ts`, appelé par `ts/models/conversations.preload.ts`. Onglets : règles dans `ts/util/conversationTabs.std.ts`, barre et raccourcis dans `ts/state/smart/ConversationTabs.preload.tsx`, branchée dans `ts/components/ChatsTab.dom.tsx`. Photo choisie pour quelqu'un : `ts/util/localPhotos.dom.ts`, lue par `ts/util/avatarUtils.preload.ts`, boutons dans `ts/state/smart/LocalPhotoButton.dom.tsx`. Page de paramètres Signalz : `ts/state/smart/SignalzSettings.preload.tsx`, branchée dans `ts/components/Preferences.dom.tsx` ; textes dans `_locales/en` et `_locales/fr`.

Dans `Molly/`, tout est dans `app/src/main/java/org/thoughtcrime/securesms/conversation/v2/seenby/` : `SeenBy.kt` (calcul), `SeenByRepository.kt` (lecture de la base), `SeenByDecoration.kt` (affichage), `SeenByTyping.kt` (heures de saisie). Branché dans `ConversationFragment.kt` et `MessageContentProcessor.kt`. Onglets dans `conversation/v2/tabs/` : `ConversationTabs.kt` (règles et stockage), `ConversationTabsView.kt` (bandeau), placé dans `v2_conversation_fragment.xml`. Photo choisie pour quelqu'un : `contacts/avatars/LocalPhotos.kt` (stockage) et `LocalPhotoActivity.kt` (choix), lue par `recipients/Recipient.kt`. Paramètres Signalz dans `components/settings/app/signalz/` (route `AppSettingsRoute.Signalz` dans `feature/app-settings`) ; textes dans `res/values*/signalz_strings.xml`.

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
# Android : tester, compiler, installer sur le téléphone branché
scripts/tester-android.sh
scripts/tester-affichage-android.sh
scripts/construire-android.sh
scripts/deployer-android.sh
# Android : publier l'APK et l'index lu par le téléphone (release)
scripts/publier.sh vX.Y.Z --generate-notes
# Déclarer que la version Android suit le PC
scripts/accorder.sh "ce qui a été adapté"
```

## Règles

- **La version Android dépend de la version PC** : tout changement fait sur PC est fait aussi sur Android, dans la même tâche et le même commit, sans attendre qu'on le demande. Adapter à l'écran tactile si besoin (survol → toucher). Finir par `scripts/accorder.sh` ; sinon, tests et commit sont bloqués. Ne jamais contourner ce blocage (`--no-verify`, `ACCORD` modifié à la main).
- Changement de calcul ou de règle des onglets : ajouter d'abord un cas dans `regles/`.
- Lancer les tests avant de committer ; ne pas committer si ça casse.
- `sudo` : toujours `sudo -A` (fenêtre de mot de passe), jamais `sudo` seul ni de mot de passe en clair ; scripts et ssh : voir « sudo » dans `PROTOCOLES.md`.
- Ne jamais committer de secrets (clés, `.env`, keystores, jetons) : vérifier `.gitignore`.
- Commits courts en français, à l'impératif (« Ajoute… », « Corrige… »).
- Ne pas pousser ni publier sans qu'on le demande (sauf raccourcis de `PROTOCOLES.md`).
- Après toute modification dans `Signal-Desktop/` ou `Molly/` : `scripts/exporter-patch.sh`, sinon elle n'est pas dans le dépôt.
- Ne jamais lancer l'appli avec un vrai compte sans bac à sable (`--no-sandbox`).
