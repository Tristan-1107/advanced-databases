SET SERVEROUTPUT ON;
SET VERIFY OFF;

-- 1) Saisir deux entiers et afficher leur somme
ACCEPT nb1 NUMBER PROMPT 'Saisir le premier entier : '
ACCEPT nb2 NUMBER PROMPT 'Saisir le deuxieme entier : '

DECLARE
  v_nb1 NUMBER := &nb1;
  v_nb2 NUMBER := &nb2;
BEGIN
  DBMS_OUTPUT.PUT_LINE('Somme = ' || (v_nb1 + v_nb2));
END;
/

-- 2) Saisir un nombre et afficher sa table de multiplication
ACCEPT nb_table NUMBER PROMPT 'Saisir le nombre : '

DECLARE
  v_nombre NUMBER := &nb_table;
BEGIN
  FOR i IN 1..10 LOOP
    DBMS_OUTPUT.PUT_LINE(v_nombre || ' x ' || i || ' = ' || (v_nombre * i));
  END LOOP;
END;
/

-- 3) Fonction recursive qui retourne x^n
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

-- 4) Calculer la factorielle d’un entier strictement positif
--    et stocker le resultat dans resultatFactoriel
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

-- 5) Calculer et stocker les factorielles des 20 premiers entiers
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