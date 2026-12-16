# Protocoles

Marches à suivre pour travailler sur signal-vu-par.

**À tenir à jour** : dès qu'une étape change (nouvel outil, chemin, script, vérification, piège rencontré), corriger ce fichier dans le même commit.

**`CHANGELOG.md`** résume l'état du projet : le mettre à jour à chaque release, et dès qu'un choix technique, un piège ou un point incertain apparaît.

## Raccourcis

- **copush** : committer les changements en cours (avec `CHANGELOG.md` à jour si besoin) et pousser `main`. Aussi disponible en commande `/copush` (`.claude/commands/copush.md`).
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
4. Pour l'utiliser au quotidien sans attendre la prochaine version de Signal : fermer l'appli, supprimer le lien `versions/actuelle`, puis `scripts/mettre-a-jour.sh`.

## Mises à jour de Signal

**Automatiques** : `scripts/activer-maj-auto.sh` (une fois par machine ; `--desactiver` pour arrêter). Chaque jour, une minuterie systemd lance `scripts/mettre-a-jour.sh` : dernière version stable, patch, compilation, tests sans fenêtre. La bascule ne se fait que si tout réussit ; une notification invite alors à rouvrir l'appli.

- Menu des applications : `scripts/ajouter-au-menu.sh`, une fois par machine, quand `versions/actuelle` existe (à relancer si l'icône change)
- Vérifier tout de suite : `scripts/mettre-a-jour.sh`
- Journal : `versions/mise-a-jour.log` ; passages : `journalctl --user -u signal-vu-par-maj`

**Si une notification annonce un échec** (Signal a trop changé) : l'ancienne version continue de marcher jusqu'à son expiration. Il y a 3 essais, puis attente de la version suivante. Pour adapter le patch :

1. `scripts/exporter-patch.sh`, et committer s'il y a des changements.
2. Mettre le nouveau numéro dans `VERSION_SIGNAL`, et `mv Signal-Desktop ../Signal-Desktop-ancien`.
3. `git clone --depth 1 --branch vX.Y.Z https://github.com/signalapp/Signal-Desktop.git Signal-Desktop`, puis `git -C Signal-Desktop apply --reject ../patches/vu-par.patch` ; corriger d'après les `.rej` et les supprimer.
4. `scripts/installer.sh`, `scripts/exporter-patch.sh`, `scripts/tester.sh`, puis `FORCER=1 scripts/mettre-a-jour.sh`.
5. Supprimer l'ancienne copie et noter la version dans `CHANGELOG.md`.

## Sortir une version

1. **Vérifier** que tout compile et que les tests passent.
2. **Committer** les changements en cours, avec `CHANGELOG.md` à jour.
3. **Monter la version** en tête de `CHANGELOG.md` et dans son historique, puis un commit « Version X.Y.Z ».
4. **Taguer et publier** :
   ```bash
   git tag vX.Y.Z && git push && git push --tags
   gh release create vX.Y.Z --generate-notes
   ```
