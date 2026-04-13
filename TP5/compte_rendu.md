# Compte rendu - TP5 Transactions et controle de concurrence

## Exercice 1 - Atomicite d'une transaction

1. La table `transaction` est creee dans S1. L'ordre `CREATE TABLE` est un DDL : Oracle valide implicitement la transaction en cours avant et apres l'ordre.

2. Dans S2, apres des `INSERT`, `UPDATE` et `DELETE`, la commande `ROLLBACK` annule toutes les modifications non validees de la transaction courante. Le contenu de la table redevient celui du dernier etat valide.

3. Apres de nouveaux `INSERT` dans S2 puis une fermeture normale avec `QUIT`, les lignes sont visibles dans S1. Avec SQL*Plus, une sortie normale valide par defaut les modifications en attente.

4. Si S1 insere des lignes puis que SQL*Plus est ferme brutalement, les donnees non validees ne sont pas preservees. A la reconnexion, Oracle a annule la transaction non terminee.

5. Si une session insere des lignes puis execute un `ALTER TABLE`, Oracle effectue un commit implicite avant et apres le DDL. Le `ROLLBACK` execute ensuite ne peut donc annuler ni les insertions precedentes, ni l'ajout de la colonne `val2Transaction`.

6. Definitions :

- Une session est une connexion ouverte entre un client SQL*Plus et Oracle. Elle conserve son contexte : utilisateur, parametres, transactions successives.
- Une transaction est une suite d'operations SQL executees comme une unite logique. Elle commence avec la premiere operation transactionnelle et se termine par `COMMIT` ou `ROLLBACK`.
- `COMMIT` valide definitivement les modifications. Elles deviennent visibles et durables.
- `ROLLBACK` annule les modifications non validees depuis le debut de la transaction ou depuis le dernier point de sauvegarde.
- Les ordres DDL comme `CREATE TABLE` ou `ALTER TABLE` provoquent des commits implicites.

## Exercice 2 - Transactions concurrentes

### Isolation des transactions

En isolation par defaut Oracle, c'est-a-dire `READ COMMITTED`, une transaction voit ses propres modifications non validees. Les autres transactions ne les voient pas tant qu'il n'y a pas eu `COMMIT`.

Dans le scenario T1/T2 :

- T1 reserve des places sans valider : T1 voit les nouvelles valeurs.
- T2 lit les memes lignes avant le commit de T1 : T2 voit encore l'ancien etat valide.
- Si T1 execute `ROLLBACK`, la base revient a son etat initial.
- Si T1 recommence puis execute `COMMIT`, T2 voit les nouvelles valeurs lors de sa lecture suivante.

Cela correspond a `READ COMMITTED` : chaque requete lit uniquement des donnees validees au debut de la requete.

### COMMIT et ROLLBACK

Un `ROLLBACK` annule la transaction en cours. Ensuite, un nouveau `COMMIT` ou `ROLLBACK` n'a plus d'effet utile car la session se trouve deja au debut d'une nouvelle transaction.

Un `COMMIT` rend les donnees durables. Apres validation, un `ROLLBACK` ne peut plus revenir a l'ancien etat.

### Isolation incomplete en READ COMMITTED

En mode `READ COMMITTED`, on peut reproduire une mise a jour perdue si les transactions calculent leurs nouvelles valeurs a partir d'anciennes lectures.

Etat initial :

- Vol `V1` : `nbrPlacesReserveesVol = 0`
- Client `C1` : `nbrPlacesReserveesClient = 0`
- Client `C2` : `nbrPlacesReserveesClient = 0`

Execution :

- T1 lit le vol et `C1`.
- T2 lit le vol et `C2`.
- T1 reserve 2 places et ecrit `nbrPlacesReserveesVol = 2`, puis commit.
- T2, qui avait lu l'ancien total 0, reserve 3 places et ecrit `nbrPlacesReserveesVol = 3`, puis commit.

Etat final attendu :

- `C1` a 2 places.
- `C2` a 3 places.
- La somme des places reservees par les clients vaut 5.
- Le vol indique seulement 3 places reservees.

La base est incoherente : chaque transaction est correcte seule, mais l'execution concurrente a perdu la mise a jour de T1 sur le vol.

### Isolation complete en SERIALIZABLE

En mode `SERIALIZABLE`, Oracle empeche ce scenario. La deuxieme transaction qui tente de modifier une ligne deja modifiee depuis le debut de son instantane transactionnel est rejetee, typiquement avec :

```text
ORA-08177: can't serialize access for this transaction
```

Il faut alors executer `ROLLBACK` dans la transaction rejetee, puis la relancer sur le nouvel etat valide.

### Comparaison avec le verrouillage a deux phases

L'execution `r1(d) w2(d) w2(d') C2 w1(d') C1` contient un cycle de conflits :

- `r1(d)` avant `w2(d)` impose T1 avant T2.
- `w2(d')` avant `w1(d')` impose T2 avant T1.

Elle n'est donc pas serialisable par conflits.

Sous un verrouillage a deux phases strict, T1 garderait un verrou de lecture sur `d` et T2 ne pourrait pas ecrire `d` avant la fin de T1. L'execution serait bloquee ou forcee dans un ordre serialisable.

Oracle ne fonctionne pas comme un verrouillage a deux phases strict pour les lectures ordinaires. En `READ COMMITTED`, Oracle utilise une lecture coherente multiversion : un `SELECT` ne bloque pas les ecritures concurrentes. Les ecritures posent des verrous sur les lignes modifiees, et le mode `SERIALIZABLE` repose sur un instantane et peut rejeter une transaction en conflit. Conclusion : l'algorithme Oracle n'est pas le meme que le verrouillage a deux phases vu en cours.
