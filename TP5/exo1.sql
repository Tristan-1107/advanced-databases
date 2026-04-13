-- TP5 - Exercice 1 : Atomicite d'une transaction
--
-- Ce fichier regroupe toutes les commandes de l'exercice 1.
-- Le TP demande deux sessions SQL*Plus : S1 et S2.
-- Copier/coller chaque bloc dans la session indiquee.

-- ============================================================
-- Bloc 1 - Session S1 : creation de la table transaction
-- ============================================================

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN idTransaction FORMAT A24

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE transaction PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

CREATE TABLE transaction (
  idTransaction VARCHAR2(44),
  valTransaction NUMBER(10)
);

SELECT idTransaction, valTransaction
FROM transaction
ORDER BY idTransaction;

-- ============================================================
-- Bloc 2 - Session S2 : modifications puis ROLLBACK
-- ============================================================

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN idTransaction FORMAT A24

INSERT INTO transaction(idTransaction, valTransaction) VALUES ('S2_A', 10);
INSERT INTO transaction(idTransaction, valTransaction) VALUES ('S2_B', 20);
INSERT INTO transaction(idTransaction, valTransaction) VALUES ('S2_C', 30);

UPDATE transaction
SET valTransaction = 25
WHERE idTransaction = 'S2_B';

DELETE FROM transaction
WHERE idTransaction = 'S2_C';

PROMPT Contenu vu par S2 avant ROLLBACK :
SELECT idTransaction, valTransaction
FROM transaction
ORDER BY idTransaction;

ROLLBACK;

PROMPT Contenu vu par S2 apres ROLLBACK :
SELECT idTransaction, valTransaction
FROM transaction
ORDER BY idTransaction;

-- ============================================================
-- Bloc 3 - Session S2 : insertion puis fermeture normale
-- ============================================================

INSERT INTO transaction(idTransaction, valTransaction) VALUES ('S2_QUIT_A', 100);
INSERT INTO transaction(idTransaction, valTransaction) VALUES ('S2_QUIT_B', 200);

PROMPT Fermer normalement SQL*Plus avec QUIT.
PROMPT Avec SQL*Plus, cette fermeture valide les modifications en attente.

-- Commande a executer dans S2 :
-- QUIT

-- ============================================================
-- Bloc 4 - Session S1 : observation apres le QUIT de S2
-- ============================================================

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN idTransaction FORMAT A24

SELECT idTransaction, valTransaction
FROM transaction
ORDER BY idTransaction;

-- Resultat attendu : S1 voit les lignes S2_QUIT_A et S2_QUIT_B.

-- ============================================================
-- Bloc 5 - Session S1 : fermeture brutale sans validation
-- ============================================================

INSERT INTO transaction(idTransaction, valTransaction) VALUES ('S1_CRASH_A', 1000);
INSERT INTO transaction(idTransaction, valTransaction) VALUES ('S1_CRASH_B', 2000);

SELECT idTransaction, valTransaction
FROM transaction
ORDER BY idTransaction;

PROMPT Fermer maintenant brutalement SQL*Plus, sans COMMIT, ROLLBACK ou QUIT.

-- ============================================================
-- Bloc 6 - Nouvelle session : verification apres reconnexion
-- ============================================================

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN idTransaction FORMAT A24

SELECT idTransaction, valTransaction
FROM transaction
WHERE idTransaction LIKE 'S1_CRASH_%'
ORDER BY idTransaction;

-- Resultat attendu : aucune ligne S1_CRASH.
-- Les insertions non validees ont ete annulees par Oracle.

-- ============================================================
-- Bloc 7 - Nouvelle session : DDL puis ROLLBACK
-- ============================================================

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN idTransaction FORMAT A24

INSERT INTO transaction(idTransaction, valTransaction) VALUES ('DDL_A', 3000);
INSERT INTO transaction(idTransaction, valTransaction) VALUES ('DDL_B', 4000);

ALTER TABLE transaction
ADD val2Transaction NUMBER(10);

ROLLBACK;

DESC transaction

SELECT idTransaction, valTransaction, val2Transaction
FROM transaction
WHERE idTransaction LIKE 'DDL_%'
ORDER BY idTransaction;

-- Resultat attendu :
-- - la colonne val2Transaction existe ;
-- - les lignes DDL_A et DDL_B restent presentes.
-- Explication : un ordre DDL provoque un commit implicite avant et apres son execution.

-- ============================================================
-- Conclusion
-- ============================================================
--
-- Une session est une connexion ouverte entre SQL*Plus et Oracle.
-- Une transaction est une suite d'operations SQL executees comme une unite logique.
-- COMMIT valide definitivement les modifications.
-- ROLLBACK annule les modifications non validees.
-- Les ordres DDL comme CREATE TABLE et ALTER TABLE provoquent des commits implicites.
