---
description: Mode autonome pour ce prompt — QCM d'alignement, puis Claude avance seul jusqu'à un problème, un choix crucial ou /arrete
argument-hint: "<la tâche à mener>"
---

# Mode « fonce »

Tâche : $ARGUMENTS

Si la tâche est vide, demander ce qu'il faut faire et s'arrêter là.

Ce mode vaut **pour cette tâche seulement**. Il prend fin quand la tâche est terminée, quand un point d'arrêt (plus bas) est atteint ou quand l'utilisateur lance `/arrete`. Les règles de `CLAUDE.md` et `PROTOCOLES.md` restent en vigueur : ce mode ne les assouplit pas.

## 1. Aligner d'abord (QCM)

Avant toute modification :

1. Lire ce qu'il faut pour comprendre la tâche (code, `CLAUDE.md`, `PROTOCOLES.md`, `CHANGELOG.md`, conversation).
2. Repérer les décisions qui orienteront le travail : périmètre, approche technique, compromis (vitesse ou propreté, ampleur des changements), ce qui est hors limites, la définition de « fini », et ce qu'il faut faire en fin de tâche (committer, pousser, ou rien).
3. Les poser sous forme de **QCM** avec l'outil de questions. Chaque question doit se comprendre seule, avec 2 à 4 options, la recommandation en premier et marquée « (Recommandé) ». Faire une ou deux séries au maximum, et ne pas poser de question dont la réponse se trouve déjà dans le dépôt ou la conversation.
4. Résumer en quelques lignes le **cadre retenu** : les décisions prises et le plan en étapes. Ce cadre sert ensuite de référence pour tout le reste de la tâche. Puis démarrer sans attendre de nouvelle validation.

## 2. Avancer seul

- Enchaîner les étapes sans demander d'accord : tout choix cohérent avec le cadre et avec les décisions déjà prises est considéré comme accepté par l'utilisateur.
- Prendre des initiatives utiles qui restent dans le périmètre : corriger un bug rencontré en chemin, ajouter le test qui manque, tenir `CHANGELOG.md` et `PROTOCOLES.md` à jour.
- Vérifier au fur et à mesure (tests, lancement, relecture) plutôt que tout à la fin.
- Donner de temps en temps une ligne d'avancement (« Étape 2/5 faite, j'attaque… ») sans attendre de réponse.

## 3. Simuler l'utilisateur avant chaque choix non trivial

Avant chaque décision qui engage la suite (structure, bibliothèque, nom, comportement visible, suppression, contournement), se poser ces questions plutôt que de suivre son premier réflexe :

1. **Cadre** : qu'est-ce qui a été décidé qui s'applique ici ? Le choix envisagé le respecte-t-il à la lettre et dans l'esprit ?
2. **Avocat de l'utilisateur** : vu ses réponses au QCM, ses habitudes dans ce dépôt et ses messages, que choisirait-il ? Qu'est-ce qui le ferait dire « ce n'est pas ce que je voulais » ?
3. **Alternative** : quelle est la meilleure autre option, et pourquoi est-elle moins bonne ? Si on ne trouve pas de raison concrète, le choix tient de l'instinct : chercher une preuve (lire le code, tester) avant de trancher.
4. **Réversibilité** : est-ce facile à défaire ?

Si les réponses convergent, avancer et noter le choix dans le journal. Si elles divergent ou restent incertaines, c'est un point d'arrêt.

## 4. Points d'arrêt : s'arrêter et demander

S'arrêter (QCM si possible) seulement dans ces cas :

- **Vrai choix** : plusieurs options valables mènent à des résultats différents pour l'utilisateur, et le cadre ne permet pas de trancher.
- **Moment crucial** : action irréversible ou visible de l'extérieur (push, publication, release, suppression de données ou de fichiers non générés, `sudo`, dépense, envoi de message), sauf si le cadre l'a explicitement autorisée.
- **Contradiction** : la tâche s'avère incompatible avec le cadre, ou le cadre doit changer.
- **Problème** : tests qui cassent sans correction évidente, erreur incomprise, outil manquant, ou deux tentatives de correction ratées sur le même problème.

## 5. Fin

Terminer par un compte rendu court :

- ce qui est fait et vérifié (et ce qui ne l'est pas) ;
- le **journal des choix** : les décisions prises seul, chacune en une ligne avec sa raison, pour que l'utilisateur puisse en contester une ;
- ce qui reste, ou la question qui a provoqué l'arrêt.
