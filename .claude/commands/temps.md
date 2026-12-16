---
description: Estime le temps de chaque point déjà prévu (plan en cours, puis « à faire » du CHANGELOG), sans rien modifier
argument-hint: "[point précis à estimer]"
---

Estime le temps nécessaire pour chaque point **déjà prévu**, **sans lancer d'action ni modifier de fichier**. Ce n'est pas un arrêt : si le mode « fonce » est actif, il reste actif. N'invente pas de nouveaux points, mais signale en une ligne ceux qui manquent de façon évidente.

Point précis demandé par l'utilisateur, s'il y en a un : $ARGUMENTS

## 1. Trouver les points prévus

Dans cet ordre :

1. le plan de la tâche en cours dans la conversation (étapes de `/fonce`, plan annoncé) : seulement les étapes qui ne sont pas encore faites ;
2. la section « à faire » / « incertitudes » de `CHANGELOG.md` ;
3. les autres listes de travail du dépôt, s'il y en a (`TODO`, feuille de route, issues citées dans la conversation).

S'il n'y a aucun point prévu, le dire et s'arrêter.

## 2. Estimer

Pour chaque point, lire ce qu'il faut du code concerné pour ne pas estimer à l'aveugle, puis donner :

- **Claude** : le temps de travail de Claude, sous forme de fourchette (« 10–20 min »), vérifications comprises ;
- **Toi** : le temps que l'utilisateur devra y passer (réponses, tests dans le vrai jeu ou sur l'appareil, relecture, déploiement), ou « — » si rien ;
- **Confiance** : haute, moyenne ou basse, avec en quelques mots ce qui fait varier l'estimation (code inconnu, dépendance externe, comportement à vérifier en vrai).

Se remettre en question avant d'annoncer un chiffre : qu'est-ce qui a pris plus de temps que prévu dans ce projet (voir « Pièges » du `CHANGELOG.md`) ? Quelle partie risque de cacher du travail ? Préférer une fourchette honnête et large à un chiffre précis inventé.

## 3. Répondre

Un tableau court, puis le total :

| Point | Claude | Toi | Confiance |
|---|---|---|---|

- **Total** : la fourchette pour Claude et celle pour l'utilisateur.
- **Ordre conseillé** en une ligne si les dépendances l'imposent, et le point le plus incertain.

Ensuite, si le mode « fonce » est actif, que la tâche n'est pas finie et qu'aucune question n'attend de réponse, reprendre là où elle en était. Sinon, attendre.
