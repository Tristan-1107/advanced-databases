# TP5 - Transactions et controle de concurrence

Ce dossier contient le rendu du TP et deux fichiers SQL regroupant les commandes des exercices.

## Fichiers principaux

- `compte_rendu.md` : reponses et conclusions du TP.
- `exo1.sql` : toutes les commandes de l'exercice 1.
- `exo2.sql` : toutes les commandes de l'exercice 2.

## Exercice 1

Ouvrir `exo1.sql` et copier/coller les blocs dans les sessions indiquees (`S1`, `S2`, nouvelle session). Les blocs sont deja ranges dans l'ordre du TP.

## Exercice 2

Ouvrir `exo2.sql`. Chaque scenario contient un ordre d'execution et des blocs a copier/coller dans deux sessions SQL*Plus.

Relancer le bloc 0 d'initialisation avant chaque scenario afin de repartir de l'etat initial. Dans le scenario `SERIALIZABLE`, une des transactions doit etre rejetee avec une erreur du type `ORA-08177`.
