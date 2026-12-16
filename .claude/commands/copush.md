---
description: Committe les changements en cours et pousse main (raccourci « copush » de PROTOCOLES.md)
argument-hint: "[précision sur le message de commit]"
allowed-tools: Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git add:*), Bash(git commit:*), Bash(git push:*)
---

Applique le raccourci **copush** de `PROTOCOLES.md` : committer les changements en cours et pousser `main`. Lancer `/copush` vaut demande explicite de pousser.

Précision éventuelle de l'utilisateur : $ARGUMENTS

1. **État** : `git status` et `git diff` (y compris les fichiers non suivis). S'il n'y a rien à committer et rien à pousser, le dire et s'arrêter.
2. **Branche** : vérifier qu'on est sur `main`. Sinon, s'arrêter et demander.
3. **Secrets** : ne jamais ajouter de `.env`, clés, keystores ou jetons. Si un tel fichier apparaît, s'arrêter et le signaler (et proposer de l'ajouter à `.gitignore`).
4. **Tests** : lancer la commande de la section « Vérifier » (ou « Vérifier un changement »…) de `PROTOCOLES.md` si elle est remplie. S'ils échouent, ne pas committer : montrer l'erreur et s'arrêter.
5. **CHANGELOG / PROTOCOLES** : si le changement est notable (fonction, choix technique, piège, incertitude), mettre `CHANGELOG.md` à jour ; si une marche à suivre a changé, corriger `PROTOCOLES.md`. Dans le même commit.
6. **Commit** : ajouter les fichiers concernés par leur nom (pas de `git add -A` aveugle), message court en français à l'impératif (« Ajoute… », « Corrige… »), terminé par la ligne d'attribution habituelle.
7. **Push** : `git push` (vers `origin main`). En cas de refus (retard sur le distant), ne pas forcer : signaler et proposer `git pull --rebase`.
8. **Compte rendu** : une ou deux lignes — le hash et le message du commit, et le résultat du push.
