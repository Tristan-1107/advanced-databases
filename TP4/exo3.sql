SET SERVEROUTPUT ON;

-- Nettoyage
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

-- Table clients
CREATE TABLE clients (
  id_client NUMBER(10) NOT NULL,
  nom VARCHAR2(50) NOT NULL,
  adresse VARCHAR2(100) NOT NULL,
  ville VARCHAR2(50) NOT NULL,
  date_creation DATE DEFAULT SYSDATE NOT NULL,
  CONSTRAINT clients_pk PRIMARY KEY (id_client)
);

-- Sequence pour la generation automatique d’identifiants
CREATE SEQUENCE seq_clients
  START WITH 2
  INCREMENT BY 1;

-- Specification du package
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

-- Corps du package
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

-- Tests
BEGIN
  pkg_gestion_clients.ajouter_client(1, 'Ali', '10 rue Victor Hugo', 'Paris');
  pkg_gestion_clients.ajouter_client('Nora', '25 avenue de France', 'Lyon');
  pkg_gestion_clients.ajouter_client(1, 'Doublon', '3 rue de Lille', 'Lille');
  pkg_gestion_clients.ajouter_client(3, NULL, 'Adresse de test', 'Marseille');
  COMMIT;
END;
/