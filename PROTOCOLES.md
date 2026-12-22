# Protocoles

Marches à suivre pour travailler sur signalz.

**À tenir à jour** : dès qu'une étape change (nouvel outil, chemin, script, vérification, piège rencontré), corriger ce fichier dans le même commit.

**`CHANGELOG.md`** résume l'état du projet : le mettre à jour à chaque release, et dès qu'un choix technique, un piège ou un point incertain apparaît.

## Raccourcis

- **copush** : committer les changements en cours (avec `CHANGELOG.md` à jour si besoin) et pousser `main`. Aussi disponible en commande `/co` (`.claude/commands/co.md`).
- **sors** : sortir une version (section « Sortir une version »).
- **copor** : copush puis sors ; équivaut à « copush sors ».
- **`/fonce <tâche>`** : mode autonome pour cette tâche. Claude pose d'abord un QCM pour s'aligner, puis avance seul en remettant en question ses propres choix. Il s'arrête sur un vrai choix, un moment crucial (push, suppression, `sudo`…) ou un problème, et finit par un journal des choix qu'il a faits.
- **`/avancement`** : récap court de l'avancement (fait, en cours, choix faits, suite), sans rien modifier. Pendant que Claude travaille, `/btw où en es-tu ?` donne la même chose sans l'interrompre.
- **`/temps [point]`** : estime le temps de chaque point déjà prévu (plan en cours, puis « à faire » du `CHANGELOG.md`) : fourchette pour Claude, temps pour toi, niveau de confiance et total. Ne modifie rien.
- **`/arrete`** : arrête le mode « fonce » et fait le point. Pour couper net une action en cours, appuyer sur Échap.

## Prérequis (une fois par machine)

- **git**, **npm** et un compilateur C++ (`build-essential`). Node et pnpm aux versions exigées par Signal sont installés dans `outils/` par `scripts/installer.sh`.
- **Bac à sable d'Electron** : `scripts/autoriser-bac-a-sable.sh` (sudo), une fois par machine : la copie autorisée, dans `outils/`, sert à toutes les versions.
- **gh** connecté au compte GitHub (`gh auth status`).
- **sudo sans terminal** (pour Claude Code, qui n'a pas de terminal où taper un mot de passe) : une fenêtre demande le mot de passe à la place.
  ```bash
  mkdir -p ~/.local/bin
  printf '#!/bin/sh\nexec zenity --entry --hide-text --title="Mot de passe" --text="${1:-Mot de passe :}" 2>/dev/null\n' > ~/.local/bin/askpass
  chmod +x ~/.local/bin/askpass
  ```
  Puis, dans `~/.claude/settings.json` : `"env": { "SUDO_ASKPASS": "/home/<utilisateur>/.local/bin/askpass" }`. Vérifier avec `sudo -A true` (la fenêtre doit s'ouvrir).

## sudo

- **Commande ponctuelle** : `sudo -A …` (fenêtre de mot de passe). Jamais `sudo` seul depuis Claude Code : il échoue faute de terminal.
- **Dans un script**, en tête, pour qu'il marche aussi bien dans un terminal que lancé par Claude :
  ```bash
  # sudo : mot de passe dans le terminal s'il y en a un, sinon dans une fenêtre (askpass)
  if [ ! -t 0 ]; then
    export SUDO_ASKPASS="${SUDO_ASKPASS:-$HOME/.local/bin/askpass}"
    [ -x "$SUDO_ASKPASS" ] || { echo "Pas de terminal ni de $SUDO_ASKPASS : voir Prérequis de PROTOCOLES.md" >&2; exit 1; }
    sudo() { command sudo -A "$@"; }
  fi
  ```
- **Sur une autre machine (ssh)** : la fenêtre s'ouvre sur le PC et le mot de passe passe par ssh. Copier le script distant, puis le lancer en root d'un seul `sudo` :
  ```bash
  if [ -t 0 ]; then ssh -t machine 'sudo bash /tmp/script.sh'
  else "${SUDO_ASKPASS:-$HOME/.local/bin/askpass}" "Mot de passe sudo de machine" | ssh machine "sudo -S -p '' bash /tmp/script.sh"; fi
  ```
- **Action répétée et bien délimitée** (lanceur, bouton) : règle `NOPASSWD` dans `/etc/sudoers.d/`, limitée aux commandes exactes. Jamais `NOPASSWD: ALL`, jamais de mot de passe dans un fichier ou une variable.

## Vérifier

```bash
scripts/tester.sh
```

Teste `Signal-Desktop/` (ou le dossier donné), sans fenêtre, avec un faux serveur local. Fermer d'abord l'appli si elle a été lancée avec `--dev`.

## Modifier le code

1. Modifier dans `Signal-Desktop/`.
2. `scripts/tester.sh` (compile aussi), puis `scripts/lancer.sh --dev` pour voir.
3. `scripts/exporter-patch.sh`, puis committer `patches/vu-par.patch`.
4. Pour l'utiliser au quotidien sans attendre la prochaine version de Signal : `RECONSTRUIRE=1 scripts/mettre-a-jour.sh`, puis fermer et rouvrir l'appli.

## Garder Android accordé au PC

Le code ne peut pas être partagé (TypeScript d'un côté, Kotlin de l'autre). Le lien tient à trois choses : les règles communes du dossier `regles/`, testées des deux côtés ; `ACCORD`, l'empreinte du patch PC et des règles que la version Android a suivis ; le crochet `.githooks/pre-commit`, qui refuse un commit si cette empreinte a changé.

1. Modifier le PC (section précédente) et les règles si le calcul change.
2. Faire le même changement dans `Molly/`.
3. `scripts/accorder.sh "ce qui a été adapté"` : exporte les patchs, teste Android, met `ACCORD` à jour. Si rien n'est à faire côté Android, dire pourquoi.
4. `scripts/tester.sh`, puis committer le tout ensemble.

Une fois par copie du dépôt : `git config core.hooksPath .githooks`.

## Android

- **Préparer** : `scripts/installer-android.sh` (JDK dans `outils/`, SDK dans `~/Android/Sdk`, copie de Molly).
- **Compiler** : `scripts/construire-android.sh` donne `versions/signalz.apk`, signé, avec un numéro interne plus grand que celui du dernier APK publié.
- **Clé de signature** : `~/.config/signalz/` (clé et mot de passe), jamais dans le dépôt. **À sauvegarder hors du PC** : sans elle, il faut désinstaller l'appli et réassocier le téléphone.
- **Mises à jour du téléphone** : une fois par jour, Signalz lit `index-v1.json` dans la dernière release, télécharge l'APK en Wi-Fi et affiche une notification pour l'installer. Réglage : Paramètres > Mises à jour de l'application. **Toute release doit contenir cet index** : toujours publier avec `scripts/publier.sh`.
- **Installer à la main** (la première fois) : activer le débogage USB sur le téléphone, le brancher, puis `scripts/deployer-android.sh`. Les données sont gardées.
- **Première fois** : dans Signalz sur le téléphone, choisir d'associer l'appli à un compte existant, puis scanner le code depuis Signal > Paramètres > Appareils associés. **Ne jamais y enregistrer le numéro** : cela déconnecterait le Signal officiel.
- **Test de l'affichage** : `scripts/tester-affichage-android.sh [DOSSIER]` ouvre un faux groupe dans un émulateur jetable, sans compte, et copie des captures. À lancer après un changement d'affichage.
- **Nouvelle version de Molly** : au moins tous les 90 jours, sinon l'appli expire. Changer `VERSION_MOLLY`, renommer `Molly/`, relancer `scripts/installer-android.sh` ; si le patch ne passe pas, l'appliquer avec `git apply --reject` et corriger. Puis accorder, compiler, installer.

## Mises à jour de Signal

**Automatiques** : `scripts/activer-maj-auto.sh` (une fois par machine ; `--desactiver` pour arrêter). Chaque jour, une minuterie systemd lance `scripts/mettre-a-jour.sh` : dernière version stable, patch, compilation, tests sans fenêtre. La bascule ne se fait que si tout réussit ; une notification invite alors à rouvrir l'appli.

- Menu des applications : `scripts/ajouter-au-menu.sh`, une fois par machine, quand `versions/actuelle` existe (à relancer si l'icône change)
- Vérifier tout de suite : `scripts/mettre-a-jour.sh`
- **Android** : une seconde minuterie lance `scripts/mettre-a-jour-android.sh`. Si Molly a une nouvelle version stable, il reprend le patch de la dernière release (pas le travail en cours), compile, teste, signe et **publie** `vX.Y.Z-molly-A.B.C-D`. `ESSAI=1` : tout faire sauf publier. Journal : `versions/mise-a-jour-android.log`. La copie de travail `Molly/` ne change pas : la mettre à jour (section « Android ») avant la release suivante, `construire-android.sh` refuse sinon.
- Journal : `versions/mise-a-jour.log` ; passages : `journalctl --user -u signal-vu-par-maj`

**Si une notification annonce un échec** (Signal a trop changé) : l'ancienne version continue de marcher jusqu'à son expiration. Il y a 3 essais, puis attente de la version suivante. Pour adapter le patch :

1. `scripts/exporter-patch.sh`, et committer s'il y a des changements.
2. Mettre le nouveau numéro dans `VERSION_SIGNAL`, et `mv Signal-Desktop ../Signal-Desktop-ancien`.
3. `git clone --depth 1 --branch vX.Y.Z https://github.com/signalapp/Signal-Desktop.git Signal-Desktop`, puis `git -C Signal-Desktop apply --reject ../patches/vu-par.patch` ; corriger d'après les `.rej` et les supprimer.
4. `scripts/installer.sh`, `scripts/exporter-patch.sh`, `scripts/tester.sh`, puis `FORCER=1 scripts/mettre-a-jour.sh`.
5. Supprimer l'ancienne copie et noter la version dans `CHANGELOG.md`.

## Sortir une version

1. **Vérifier** : `scripts/tout-verifier.sh X.Y.Z` (affichage Android, tests Android, APK, tests PC ; arrêt au premier échec, journal `versions/verification.log`). Le script écrit son avancement dans `~/.claude/progres/signal-vu-par/verification`, affiché par la barre d'état ; supprimer ce fichier une fois le résultat annoncé, sinon « ✓ » reste. Toute autre tâche de fond écrit aussi le sien (règle et format : `~/.claude/CLAUDE.md`).
2. **Committer** les changements en cours, avec `CHANGELOG.md` à jour.
3. **Monter la version** en tête de `CHANGELOG.md` et dans son historique, puis un commit « Version X.Y.Z ».
4. **Taguer et publier** :
   ```bash
   git tag vX.Y.Z && git push && git push origin vX.Y.Z
   scripts/publier.sh vX.Y.Z --generate-notes
   ```
   L'APK doit venir de l'étape 1 ou de `scripts/construire-android.sh` : chaque APK publié a son propre numéro interne. `publier.sh` joint l'APK et l'index des mises à jour. La version PC n'est pas jointe : elle se compile sur le PC (`scripts/installer.sh`).
