SET SERVEROUTPUT ON;

-- Creation de la table emp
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

-- Insertion de quelques donnees
INSERT INTO emp(matr, nom, sal, adresse, dep) VALUES (1, 'Karim', 2100, '12 rue Victor Hugo', 92000);
INSERT INTO emp(matr, nom, sal, adresse, dep) VALUES (2, 'Leila', 3200, '8 avenue Foch', 75000);
INSERT INTO emp(matr, nom, sal, adresse, dep) VALUES (3, 'Salim', 1900, '5 boulevard Voltaire', 10);
INSERT INTO emp(matr, nom, sal, adresse, dep) VALUES (5, 'Ines', NULL, '3 rue des Ecoles', 92000);
COMMIT;

-- 1) Inserer un nouvel employe avec un ROWTYPE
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

-- 2) Supprimer les employes dont dep = 10 et afficher le nombre de lignes supprimees
DECLARE
  v_nb_lignes NUMBER;
BEGIN
  DELETE FROM emp WHERE dep = 10;
  v_nb_lignes := SQL%ROWCOUNT;

  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Nombre de lignes supprimees : ' || v_nb_lignes);
END;
/

-- 3) Somme des salaires avec curseur explicite et LOOP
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

-- 4) Salaire moyen avec curseur explicite et LOOP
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

-- 5) Somme des salaires avec FOR IN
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

-- 5) Salaire moyen avec FOR IN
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

-- 6) Afficher les noms des employes des departements 92000 et 75000
--    avec un curseur parametre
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