-- TP5 - Exercice 2 : Transactions concurrentes
--
-- Ce fichier regroupe toutes les commandes de l'exercice 2.
-- Le TP demande deux sessions SQL*Plus : T1/S1 et T2/S2.
-- Copier/coller chaque bloc dans la session indiquee, dans l'ordre donne.

-- ============================================================
-- Bloc 0 - Initialisation commune
-- A relancer avant chaque scenario.
-- ============================================================

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN idVol FORMAT A8
COLUMN idClient FORMAT A8
COLUMN prenomClient FORMAT A16
COLUMN id FORMAT A12

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE client PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE vol PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE demo_oracle_2pl PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

CREATE TABLE vol (
  idVol VARCHAR2(44),
  capaciteVol NUMBER(10),
  nbrPlacesReserveesVol NUMBER(10),
  CONSTRAINT vol_pk PRIMARY KEY (idVol)
);

CREATE TABLE client (
  idClient VARCHAR2(44),
  prenomClient VARCHAR2(11),
  nbrPlacesReserveesClient NUMBER(10),
  CONSTRAINT client_pk PRIMARY KEY (idClient)
);

CREATE TABLE demo_oracle_2pl (
  id VARCHAR2(12),
  valeur NUMBER(10),
  CONSTRAINT demo_oracle_2pl_pk PRIMARY KEY (id)
);

INSERT INTO vol(idVol, capaciteVol, nbrPlacesReserveesVol)
VALUES ('V1', 5, 0);

INSERT INTO client(idClient, prenomClient, nbrPlacesReserveesClient)
VALUES ('C1', 'Alice', 0);

INSERT INTO client(idClient, prenomClient, nbrPlacesReserveesClient)
VALUES ('C2', 'Bob', 0);

INSERT INTO demo_oracle_2pl(id, valeur) VALUES ('d', 0);
INSERT INTO demo_oracle_2pl(id, valeur) VALUES ('dprime', 0);

COMMIT;

SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
ORDER BY idVol;

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
ORDER BY idClient;

SELECT id, valeur
FROM demo_oracle_2pl
ORDER BY id;

-- ============================================================
-- Scenario 1 - Isolation READ COMMITTED
-- ============================================================
-- Ordre d'execution :
-- 1. T1 execute le bloc 1A.
-- 2. T2 execute le bloc 1B.
-- 3. T1 execute le bloc 1C.
-- 4. T2 execute le bloc 1D.
-- 5. T1 execute le bloc 1E.
-- 6. T2 execute le bloc 1F.

-- Bloc 1A - Session T1 : reserver sans valider

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN idVol FORMAT A8
COLUMN idClient FORMAT A8
COLUMN prenomClient FORMAT A16

ALTER SESSION SET ISOLATION_LEVEL = READ COMMITTED;

UPDATE client
SET nbrPlacesReserveesClient = 2
WHERE idClient = 'C1';

UPDATE vol
SET nbrPlacesReserveesVol = 2
WHERE idVol = 'V1';

PROMPT T1 voit ses propres modifications non validees :
SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
ORDER BY idVol;

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
ORDER BY idClient;

-- Bloc 1B - Session T2 : lire avant validation de T1

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN idVol FORMAT A8
COLUMN idClient FORMAT A8
COLUMN prenomClient FORMAT A16

ALTER SESSION SET ISOLATION_LEVEL = READ COMMITTED;

PROMPT T2 ne voit pas les modifications non validees de T1 :
SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
ORDER BY idVol;

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
ORDER BY idClient;

-- Bloc 1C - Session T1 : annuler

ROLLBACK;

PROMPT T1 apres ROLLBACK :
SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
ORDER BY idVol;

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
ORDER BY idClient;

-- Bloc 1D - Session T2 : verifier apres ROLLBACK de T1

PROMPT T2 apres le ROLLBACK de T1 : aucun changement.
SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
ORDER BY idVol;

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
ORDER BY idClient;

-- Bloc 1E - Session T1 : recommencer puis valider

UPDATE client
SET nbrPlacesReserveesClient = 2
WHERE idClient = 'C1';

UPDATE vol
SET nbrPlacesReserveesVol = 2
WHERE idVol = 'V1';

COMMIT;

PROMPT T1 apres COMMIT :
SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
ORDER BY idVol;

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
ORDER BY idClient;

-- Bloc 1F - Session T2 : lire apres COMMIT de T1

PROMPT T2 voit maintenant les modifications validees de T1 :
SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
ORDER BY idVol;

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
ORDER BY idClient;

-- ============================================================
-- Scenario 2 - Mise a jour perdue en READ COMMITTED
-- Relancer le bloc 0 avant ce scenario.
-- ============================================================
-- Ordre d'execution :
-- 1. T1 execute le bloc 2A.
-- 2. T2 execute le bloc 2B.
-- 3. T1 execute le bloc 2C.
-- 4. T2 execute le bloc 2D.
-- 5. Observer l'etat final avec le bloc 2E.

-- Bloc 2A - Session T1 : lectures initiales

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN idVol FORMAT A8
COLUMN idClient FORMAT A8
COLUMN prenomClient FORMAT A16

ALTER SESSION SET ISOLATION_LEVEL = READ COMMITTED;

SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
WHERE idVol = 'V1';

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
WHERE idClient = 'C1';

-- Bloc 2B - Session T2 : lectures initiales

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN idVol FORMAT A8
COLUMN idClient FORMAT A8
COLUMN prenomClient FORMAT A16

ALTER SESSION SET ISOLATION_LEVEL = READ COMMITTED;

SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
WHERE idVol = 'V1';

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
WHERE idClient = 'C2';

-- Bloc 2C - Session T1 : reservation de 2 places puis COMMIT

UPDATE client
SET nbrPlacesReserveesClient = 2
WHERE idClient = 'C1';

UPDATE vol
SET nbrPlacesReserveesVol = 2
WHERE idVol = 'V1';

COMMIT;

-- Bloc 2D - Session T2 : reservation de 3 places puis COMMIT
-- T2 ecrit le total du vol a 3 a partir de son ancienne lecture.

UPDATE client
SET nbrPlacesReserveesClient = 3
WHERE idClient = 'C2';

UPDATE vol
SET nbrPlacesReserveesVol = 3
WHERE idVol = 'V1';

COMMIT;

-- Bloc 2E - Observation de l'etat incoherent

SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
ORDER BY idVol;

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
ORDER BY idClient;

SELECT
  (SELECT SUM(nbrPlacesReserveesClient) FROM client) AS total_clients,
  (SELECT nbrPlacesReserveesVol FROM vol WHERE idVol = 'V1') AS total_vol
FROM dual;

-- Resultat attendu :
-- total_clients = 5, mais total_vol = 3.

-- ============================================================
-- Scenario 3 - Isolation complete en SERIALIZABLE
-- Relancer le bloc 0 avant ce scenario.
-- ============================================================
-- Ordre d'execution :
-- 1. T1 execute le bloc 3A.
-- 2. T2 execute le bloc 3B.
-- 3. T1 execute le bloc 3C.
-- 4. T2 execute le bloc 3D.
-- 5. Observer l'etat final avec le bloc 3E.

-- Bloc 3A - Session T1 : debut de transaction SERIALIZABLE

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN idVol FORMAT A8
COLUMN idClient FORMAT A8
COLUMN prenomClient FORMAT A16

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
WHERE idVol = 'V1';

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
WHERE idClient = 'C1';

-- Bloc 3B - Session T2 : debut de transaction SERIALIZABLE

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN idVol FORMAT A8
COLUMN idClient FORMAT A8
COLUMN prenomClient FORMAT A16

WHENEVER SQLERROR CONTINUE
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;

SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
WHERE idVol = 'V1';

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
WHERE idClient = 'C2';

-- Bloc 3C - Session T1 : reservation de 2 places puis COMMIT

UPDATE client
SET nbrPlacesReserveesClient = 2
WHERE idClient = 'C1';

UPDATE vol
SET nbrPlacesReserveesVol = 2
WHERE idVol = 'V1';

COMMIT;

-- Bloc 3D - Session T2 : tentative concurrente rejetee

UPDATE client
SET nbrPlacesReserveesClient = 3
WHERE idClient = 'C2';

PROMPT L'ordre suivant doit provoquer ORA-08177 en SERIALIZABLE.
UPDATE vol
SET nbrPlacesReserveesVol = 3
WHERE idVol = 'V1';

ROLLBACK;

-- Bloc 3E - Observation apres rejet de T2

SELECT idVol, capaciteVol, nbrPlacesReserveesVol
FROM vol
ORDER BY idVol;

SELECT idClient, prenomClient, nbrPlacesReserveesClient
FROM client
ORDER BY idClient;

-- ============================================================
-- Scenario 4 - Exemple r1(d) w2(d) w2(d') C2 w1(d') C1
-- Relancer le bloc 0 avant ce scenario.
-- ============================================================
-- Ordre d'execution :
-- 1. S1 execute le bloc 4A.
-- 2. S2 execute le bloc 4B.
-- 3. S1 execute le bloc 4C.

-- Bloc 4A - Session S1 : r1(d)

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN id FORMAT A12

ALTER SESSION SET ISOLATION_LEVEL = READ COMMITTED;

SELECT valeur
FROM demo_oracle_2pl
WHERE id = 'd';

-- Bloc 4B - Session S2 : w2(d), w2(d'), C2
-- Cette ecriture n'est pas bloquee par le SELECT de S1.

SET AUTOCOMMIT OFF
SET ECHO ON
SET LINESIZE 160
COLUMN id FORMAT A12

ALTER SESSION SET ISOLATION_LEVEL = READ COMMITTED;

UPDATE demo_oracle_2pl
SET valeur = valeur + 10
WHERE id = 'd';

UPDATE demo_oracle_2pl
SET valeur = valeur + 10
WHERE id = 'dprime';

COMMIT;

-- Bloc 4C - Session S1 : w1(d'), C1

UPDATE demo_oracle_2pl
SET valeur = valeur + 1
WHERE id = 'dprime';

COMMIT;

SELECT id, valeur
FROM demo_oracle_2pl
ORDER BY id;

-- Conclusion :
-- Oracle ne suit pas le verrouillage a deux phases strict pour les lectures ordinaires.
-- En READ COMMITTED, un SELECT utilise une lecture coherente multiversion et ne bloque
-- pas les ecritures concurrentes. En SERIALIZABLE, Oracle peut rejeter une transaction
-- conflictuelle au lieu de bloquer toutes les lectures comme dans un 2PL strict.
