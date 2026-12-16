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
- **Bac à sable d'Electron** : `scripts/autoriser-bac-a-sable.sh` (sudo), à refaire si Electron est réinstallé.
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

Une fenêtre Signal de test s'ouvre brièvement, reliée à un faux serveur local.

## Modifier le code

1. Modifier dans `Signal-Desktop/`.
2. `scripts/tester.sh` (compile aussi), puis `scripts/lancer.sh` pour voir.
3. `scripts/exporter-patch.sh`, puis committer `patches/vu-par.patch`.

## Mettre Signal à jour

À faire au moins tous les deux mois (une compilation expire environ 90 jours après la sortie de la version).

1. `scripts/exporter-patch.sh`, et committer s'il y a des changements.
2. Mettre le nouveau numéro dans `VERSION_SIGNAL`.
3. Mettre l'ancienne copie de côté : `mv Signal-Desktop ../Signal-Desktop-ancien`.
4. `scripts/installer.sh`. Si le patch ne s'applique pas : `git -C Signal-Desktop apply --reject ../patches/vu-par.patch`, corriger les `.rej`, les supprimer, exporter le patch et relancer.
5. `scripts/autoriser-bac-a-sable.sh`, `scripts/tester.sh`, `scripts/lancer.sh`.
6. Supprimer l'ancienne copie et noter la version dans `CHANGELOG.md`.

## Sortir une version

1. **Vérifier** que tout compile et que les tests passent.
2. **Committer** les changements en cours, avec `CHANGELOG.md` à jour.
3. **Monter la version** en tête de `CHANGELOG.md` et dans son historique, puis un commit « Version X.Y.Z ».
4. **Taguer et publier** :
   ```bash
   git tag vX.Y.Z && git push && git push --tags
   gh release create vX.Y.Z --generate-notes
   ```
