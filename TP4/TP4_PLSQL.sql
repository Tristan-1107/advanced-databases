SET SERVEROUTPUT ON;
SET VERIFY OFF;
ACCEPT nb1 NUMBER PROMPT 'Saisir le premier entier : '
ACCEPT nb2 NUMBER PROMPT 'Saisir le deuxieme entier : '

DECLARE
  v_nb1 NUMBER := &nb1;
  v_nb2 NUMBER := &nb2;
BEGIN
  DBMS_OUTPUT.PUT_LINE('Somme = ' || (v_nb1 + v_nb2));
END;
/
ACCEPT nb_table NUMBER PROMPT 'Saisir le nombre : '

DECLARE
  v_nombre NUMBER := &nb_table;
BEGIN
  FOR i IN 1..10 LOOP
    DBMS_OUTPUT.PUT_LINE(v_nombre || ' x ' || i || ' = ' || (v_nombre * i));
  END LOOP;
END;
/

CREATE OR REPLACE FUNCTION puissance_recursive(
  p_x IN NUMBER,
  p_n IN NUMBER
) RETURN NUMBER
IS
BEGIN
  IF p_x IS NULL OR p_n IS NULL OR TRUNC(p_x) <> p_x OR TRUNC(p_n) <> p_n OR p_x < 0 OR p_n < 0 THEN
    RAISE_APPLICATION_ERROR(-20001, 'x et n doivent etre des entiers positifs ou nuls.');
  ELSIF p_n = 0 THEN
    RETURN 1;
  ELSE
    RETURN p_x * puissance_recursive(p_x, p_n - 1);
  END IF;
END;
/

ACCEPT x NUMBER PROMPT 'Saisir x : '
ACCEPT n NUMBER PROMPT 'Saisir n : '

BEGIN
  DBMS_OUTPUT.PUT_LINE(&x || '^' || &n || ' = ' || puissance_recursive(&x, &n));
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE resultatFactoriel PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

CREATE TABLE resultatFactoriel (
  n NUMBER(5) CONSTRAINT resultat_factoriel_pk PRIMARY KEY,
  factoriel NUMBER NOT NULL
);

ACCEPT n_factoriel NUMBER PROMPT 'Saisir un entier strictement positif : '

DECLARE
  v_n          PLS_INTEGER := &n_factoriel;
  v_factoriel  NUMBER := 1;
BEGIN
  IF v_n IS NULL OR v_n <= 0 OR TRUNC(v_n) <> v_n THEN
    RAISE_APPLICATION_ERROR(-20002, 'Le nombre doit etre un entier strictement positif.');
  END IF;

  FOR i IN 1..v_n LOOP
    v_factoriel := v_factoriel * i;
  END LOOP;

  DELETE FROM resultatFactoriel WHERE n = v_n;
  INSERT INTO resultatFactoriel(n, factoriel) VALUES (v_n, v_factoriel);

  COMMIT;

  DBMS_OUTPUT.PUT_LINE('Factorielle(' || v_n || ') = ' || v_factoriel);
  DBMS_OUTPUT.PUT_LINE('Resultat enregistre dans la table resultatFactoriel.');
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE resultatsFactoriels PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

CREATE TABLE resultatsFactoriels (
  n NUMBER(5) CONSTRAINT resultats_factoriels_pk PRIMARY KEY,
  factoriel NUMBER NOT NULL
);

DECLARE
  v_factoriel NUMBER := 1;
BEGIN
  FOR i IN 1..20 LOOP
    v_factoriel := v_factoriel * i;
    INSERT INTO resultatsFactoriels(n, factoriel) VALUES (i, v_factoriel);
  END LOOP;

  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Les factorielles de 1 a 20 ont ete enregistrees dans resultatsFactoriels.');
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE emp PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

CREATE TABLE emp (
  matr NUMBER(10) NOT NULL,
  nom VARCHAR2(50) NOT NULL,
  sal NUMBER(7,2),
  adresse VARCHAR2(96),
  dep NUMBER(10) NOT NULL,
  CONSTRAINT emp_pk PRIMARY KEY (matr)
);

INSERT INTO emp(matr, nom, sal, adresse, dep) VALUES (1, 'Karim', 2100, '12 rue Victor Hugo', 92000);
INSERT INTO emp(matr, nom, sal, adresse, dep) VALUES (2, 'Leila', 3200, '8 avenue Foch', 75000);
INSERT INTO emp(matr, nom, sal, adresse, dep) VALUES (3, 'Salim', 1900, '5 boulevard Voltaire', 10);
INSERT INTO emp(matr, nom, sal, adresse, dep) VALUES (5, 'Ines', NULL, '3 rue des Ecoles', 92000);
COMMIT;

DECLARE
  v_employe emp%ROWTYPE;
BEGIN
  v_employe.matr := 4;
  v_employe.nom := 'Youcef';
  v_employe.sal := 2500;
  v_employe.adresse := 'avenue de la Republique';
  v_employe.dep := 92002;

  INSERT INTO emp VALUES v_employe;
  COMMIT;

  DBMS_OUTPUT.PUT_LINE('Employe Youcef insere.');
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    DBMS_OUTPUT.PUT_LINE('Insertion impossible : la matricule 4 existe deja.');
END;
/

DECLARE
  v_nb_lignes NUMBER;
BEGIN
  DELETE FROM emp WHERE dep = 10;
  v_nb_lignes := SQL%ROWCOUNT;

  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Nombre de lignes supprimees : ' || v_nb_lignes);
END;
/

DECLARE
  v_salaire emp.sal%TYPE;
  v_total   NUMBER := 0;

  CURSOR c_salaires IS
    SELECT sal
    FROM emp;
BEGIN
  OPEN c_salaires;

  LOOP
    FETCH c_salaires INTO v_salaire;
    EXIT WHEN c_salaires%NOTFOUND;

    IF v_salaire IS NOT NULL THEN
      v_total := v_total + v_salaire;
    END IF;
  END LOOP;

  CLOSE c_salaires;
  DBMS_OUTPUT.PUT_LINE('Somme des salaires = ' || v_total);
END;
/

DECLARE
  v_salaire  emp.sal%TYPE;
  v_total    NUMBER := 0;
  v_compteur NUMBER := 0;

  CURSOR c_salaires IS
    SELECT sal
    FROM emp;
BEGIN
  OPEN c_salaires;

  LOOP
    FETCH c_salaires INTO v_salaire;
    EXIT WHEN c_salaires%NOTFOUND;

    IF v_salaire IS NOT NULL THEN
      v_total := v_total + v_salaire;
      v_compteur := v_compteur + 1;
    END IF;
  END LOOP;

  CLOSE c_salaires;

  IF v_compteur = 0 THEN
    DBMS_OUTPUT.PUT_LINE('Aucun salaire non NULL.');
  ELSE
    DBMS_OUTPUT.PUT_LINE('Salaire moyen = ' || ROUND(v_total / v_compteur, 2));
  END IF;
END;
/

DECLARE
  v_total NUMBER := 0;
BEGIN
  FOR v_employe IN (
    SELECT sal
    FROM emp
  ) LOOP
    IF v_employe.sal IS NOT NULL THEN
      v_total := v_total + v_employe.sal;
    END IF;
  END LOOP;

  DBMS_OUTPUT.PUT_LINE('Somme des salaires (FOR IN) = ' || v_total);
END;
/

DECLARE
  v_total    NUMBER := 0;
  v_compteur NUMBER := 0;
BEGIN
  FOR v_employe IN (
    SELECT sal
    FROM emp
  ) LOOP
    IF v_employe.sal IS NOT NULL THEN
      v_total := v_total + v_employe.sal;
      v_compteur := v_compteur + 1;
    END IF;
  END LOOP;

  IF v_compteur = 0 THEN
    DBMS_OUTPUT.PUT_LINE('Aucun salaire non NULL.');
  ELSE
    DBMS_OUTPUT.PUT_LINE('Salaire moyen (FOR IN) = ' || ROUND(v_total / v_compteur, 2));
  END IF;
END;
/

DECLARE
  CURSOR c(p_dep emp.dep%TYPE) IS
    SELECT dep, nom
    FROM emp
    WHERE dep = p_dep;
BEGIN
  FOR v_employe IN c(92000) LOOP
    DBMS_OUTPUT.PUT_LINE('Dep 92000 : ' || v_employe.nom);
  END LOOP;

  FOR v_employe IN c(75000) LOOP
    DBMS_OUTPUT.PUT_LINE('Dep 75000 : ' || v_employe.nom);
  END LOOP;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP PACKAGE pkg_gestion_clients';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4043 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE clients PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE seq_clients';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN
      RAISE;
    END IF;
END;
/

CREATE TABLE clients (
  id_client NUMBER(10) NOT NULL,
  nom VARCHAR2(50) NOT NULL,
  adresse VARCHAR2(100) NOT NULL,
  ville VARCHAR2(50) NOT NULL,
  date_creation DATE DEFAULT SYSDATE NOT NULL,
  CONSTRAINT clients_pk PRIMARY KEY (id_client)
);

CREATE SEQUENCE seq_clients
  START WITH 2
  INCREMENT BY 1;

CREATE OR REPLACE PACKAGE pkg_gestion_clients IS
  PROCEDURE ajouter_client(
    p_id_client IN clients.id_client%TYPE,
    p_nom       IN clients.nom%TYPE,
    p_adresse   IN clients.adresse%TYPE,
    p_ville     IN clients.ville%TYPE
  );

  PROCEDURE ajouter_client(
    p_nom       IN clients.nom%TYPE,
    p_adresse   IN clients.adresse%TYPE,
    p_ville     IN clients.ville%TYPE
  );
END pkg_gestion_clients;
/

CREATE OR REPLACE PACKAGE BODY pkg_gestion_clients IS

  e_nom_invalide EXCEPTION;
  e_adresse_invalide EXCEPTION;
  e_ville_invalide EXCEPTION;

  PROCEDURE verifier_client(
    p_nom     IN clients.nom%TYPE,
    p_adresse IN clients.adresse%TYPE,
    p_ville   IN clients.ville%TYPE
  ) IS
  BEGIN
    IF p_nom IS NULL OR TRIM(p_nom) IS NULL THEN
      RAISE e_nom_invalide;
    END IF;

    IF p_adresse IS NULL OR TRIM(p_adresse) IS NULL THEN
      RAISE e_adresse_invalide;
    END IF;

    IF p_ville IS NULL OR TRIM(p_ville) IS NULL THEN
      RAISE e_ville_invalide;
    END IF;
  END verifier_client;

  PROCEDURE ajouter_client(
    p_id_client IN clients.id_client%TYPE,
    p_nom       IN clients.nom%TYPE,
    p_adresse   IN clients.adresse%TYPE,
    p_ville     IN clients.ville%TYPE
  ) IS
  BEGIN
    verifier_client(p_nom, p_adresse, p_ville);

    INSERT INTO clients(id_client, nom, adresse, ville)
    VALUES (p_id_client, p_nom, p_adresse, p_ville);

    DBMS_OUTPUT.PUT_LINE('Client ajoute avec identifiant fourni : ' || p_id_client);
  EXCEPTION
    WHEN e_nom_invalide THEN
      DBMS_OUTPUT.PUT_LINE('Erreur : le nom du client est obligatoire.');
    WHEN e_adresse_invalide THEN
      DBMS_OUTPUT.PUT_LINE('Erreur : l''adresse du client est obligatoire.');
    WHEN e_ville_invalide THEN
      DBMS_OUTPUT.PUT_LINE('Erreur : la ville du client est obligatoire.');
    WHEN DUP_VAL_ON_INDEX THEN
      DBMS_OUTPUT.PUT_LINE('Erreur : un client avec l''identifiant ' || p_id_client || ' existe deja.');
    WHEN VALUE_ERROR THEN
      DBMS_OUTPUT.PUT_LINE('Erreur : valeur invalide pour l''ajout du client.');
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('Erreur inattendue : ' || SQLERRM);
  END ajouter_client;

  PROCEDURE ajouter_client(
    p_nom       IN clients.nom%TYPE,
    p_adresse   IN clients.adresse%TYPE,
    p_ville     IN clients.ville%TYPE
  ) IS
    v_id_client clients.id_client%TYPE;
  BEGIN
    verifier_client(p_nom, p_adresse, p_ville);

    SELECT seq_clients.NEXTVAL
    INTO v_id_client
    FROM dual;

    INSERT INTO clients(id_client, nom, adresse, ville)
    VALUES (v_id_client, p_nom, p_adresse, p_ville);

    DBMS_OUTPUT.PUT_LINE('Client ajoute avec identifiant genere : ' || v_id_client);
  EXCEPTION
    WHEN e_nom_invalide THEN
      DBMS_OUTPUT.PUT_LINE('Erreur : le nom du client est obligatoire.');
    WHEN e_adresse_invalide THEN
      DBMS_OUTPUT.PUT_LINE('Erreur : l''adresse du client est obligatoire.');
    WHEN e_ville_invalide THEN
      DBMS_OUTPUT.PUT_LINE('Erreur : la ville du client est obligatoire.');
    WHEN VALUE_ERROR THEN
      DBMS_OUTPUT.PUT_LINE('Erreur : valeur invalide pour l''ajout du client.');
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('Erreur inattendue : ' || SQLERRM);
  END ajouter_client;

END pkg_gestion_clients;
/

BEGIN
  pkg_gestion_clients.ajouter_client(1, 'Ali', '10 rue Victor Hugo', 'Paris');
  pkg_gestion_clients.ajouter_client('Nora', '25 avenue de France', 'Lyon');
  pkg_gestion_clients.ajouter_client(1, 'Doublon', '3 rue de Lille', 'Lille');
  pkg_gestion_clients.ajouter_client(3, NULL, 'Adresse de test', 'Marseille');
  COMMIT;
END;
/
