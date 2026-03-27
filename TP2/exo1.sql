/* 1) Département au budget le plus élevé */
SELECT dept_name
FROM department
WHERE budget = (SELECT MAX(budget) FROM department);


/* 2) Salaires et noms des enseignants qui gagnent plus que le salaire moyen */
SELECT name, salary
FROM instructor
WHERE salary > (SELECT AVG(salary) FROM instructor);


/* 3) Pour chaque enseignant, étudiants ayant suivi plus de deux cours avec lui, avec HAVING */
SELECT i.name AS enseignant,
       s.name AS etudiant,
       COUNT(*) AS nb_cours
FROM instructor i
JOIN teaches te
  ON i.ID = te.ID
JOIN takes ta
  ON te.course_id = ta.course_id
 AND te.sec_id    = ta.sec_id
 AND te.semester  = ta.semester
 AND te.year      = ta.year
JOIN student s
  ON s.ID = ta.ID
GROUP BY i.name, s.name
HAVING COUNT(*) > 2;


/* 4) Même question, sans HAVING */
SELECT *
FROM (
    SELECT i.name AS enseignant,
           s.name AS etudiant,
           COUNT(*) AS nb_cours
    FROM instructor i
    JOIN teaches te
      ON i.ID = te.ID
    JOIN takes ta
      ON te.course_id = ta.course_id
     AND te.sec_id    = ta.sec_id
     AND te.semester  = ta.semester
     AND te.year      = ta.year
    JOIN student s
      ON s.ID = ta.ID
    GROUP BY i.name, s.name
) t
WHERE nb_cours > 2;


/* 5) ID et noms des étudiants qui n’ont pas suivi de cours avant 2010 */
SELECT ID, name
FROM student
WHERE ID NOT IN (
    SELECT DISTINCT ID
    FROM takes
    WHERE year < 2010
);


/* 6) Enseignants dont le nom commence par E */
SELECT *
FROM instructor
WHERE name LIKE 'E%';


/* 7) Noms et salaires des enseignants ayant le 4e salaire le plus élevé */
SELECT name, salary
FROM instructor
WHERE salary = (
    SELECT MAX(salary)
    FROM instructor
    WHERE salary < (
        SELECT MAX(salary)
        FROM instructor
        WHERE salary < (
            SELECT MAX(salary)
            FROM instructor
            WHERE salary < (
                SELECT MAX(salary)
                FROM instructor
            )
        )
    )
);

/* Variante avec fonction analytique
SELECT name, salary
FROM (
    SELECT name, salary,
           DENSE_RANK() OVER (ORDER BY salary DESC) AS rang
    FROM instructor
) t
WHERE rang = 4;
*/


/* 8) Les trois enseignants les moins payés, affichés par salaire décroissant */
SELECT name, salary
FROM (
    SELECT name, salary
    FROM (
        SELECT name, salary
        FROM instructor
        ORDER BY salary ASC
    )
    WHERE ROWNUM <= 3
)
ORDER BY salary DESC;


/* 9) Noms des étudiants ayant suivi un cours en automne 2009, avec IN */
SELECT name
FROM student
WHERE ID IN (
    SELECT ID
    FROM takes
    WHERE semester = 'Fall'
      AND year = 2009
);


/* 10) Même question avec SOME */
SELECT name
FROM student
WHERE ID = SOME (
    SELECT ID
    FROM takes
    WHERE semester = 'Fall'
      AND year = 2009
);


/* 11) Même question avec NATURAL INNER JOIN */
SELECT DISTINCT name
FROM student
NATURAL INNER JOIN takes
WHERE semester = 'Fall'
  AND year = 2009;


/* 12) Même question avec EXISTS */
SELECT s.name
FROM student s
WHERE EXISTS (
    SELECT 1
    FROM takes t
    WHERE t.ID = s.ID
      AND t.semester = 'Fall'
      AND t.year = 2009
);


/* 13) Paires d’étudiants ayant suivi au moins un cours ensemble */
SELECT DISTINCT s1.ID AS id1, s1.name AS etudiant1,
                s2.ID AS id2, s2.name AS etudiant2
FROM takes t1
JOIN takes t2
  ON t1.course_id = t2.course_id
 AND t1.sec_id    = t2.sec_id
 AND t1.semester  = t2.semester
 AND t1.year      = t2.year
 AND t1.ID < t2.ID
JOIN student s1
  ON s1.ID = t1.ID
JOIN student s2
  ON s2.ID = t2.ID;


/* 14) Pour chaque enseignant ayant assuré un cours, nombre total d’étudiants ayant suivi ses cours, avec répétitions, tri décroissant */
SELECT i.name AS enseignant,
       COUNT(*) AS total_etudiants
FROM instructor i
JOIN teaches te
  ON i.ID = te.ID
JOIN takes ta
  ON te.course_id = ta.course_id
 AND te.sec_id    = ta.sec_id
 AND te.semester  = ta.semester
 AND te.year      = ta.year
GROUP BY i.name
ORDER BY total_etudiants DESC;


/* 15) Même question, y compris les enseignants n’ayant assuré aucun cours */
SELECT i.name AS enseignant,
       COUNT(ta.ID) AS total_etudiants
FROM instructor i
LEFT JOIN teaches te
  ON i.ID = te.ID
LEFT JOIN takes ta
  ON te.course_id = ta.course_id
 AND te.sec_id    = ta.sec_id
 AND te.semester  = ta.semester
 AND te.year      = ta.year
GROUP BY i.name
ORDER BY total_etudiants DESC;


/* 16) Pour chaque enseignant, nombre total de grades A attribués */
SELECT i.name AS enseignant,
       COUNT(*) AS nb_A
FROM instructor i
JOIN teaches te
  ON i.ID = te.ID
JOIN takes ta
  ON te.course_id = ta.course_id
 AND te.sec_id    = ta.sec_id
 AND te.semester  = ta.semester
 AND te.year      = ta.year
WHERE ta.grade = 'A'
GROUP BY i.name;


/* 17) Paires enseignant-élève avec nombre de fois où l’élève a suivi un cours de cet enseignant */
SELECT i.name AS enseignant,
       s.name AS etudiant,
       COUNT(*) AS nb_fois
FROM instructor i
JOIN teaches te
  ON i.ID = te.ID
JOIN takes ta
  ON te.course_id = ta.course_id
 AND te.sec_id    = ta.sec_id
 AND te.semester  = ta.semester
 AND te.year      = ta.year
JOIN student s
  ON s.ID = ta.ID
GROUP BY i.name, s.name;


/* 18) Paires enseignant-élève où l’élève a suivi au moins deux cours avec cet enseignant */
SELECT i.name AS enseignant,
       s.name AS etudiant,
       COUNT(*) AS nb_fois
FROM instructor i
JOIN teaches te
  ON i.ID = te.ID
JOIN takes ta
  ON te.course_id = ta.course_id
 AND te.sec_id    = ta.sec_id
 AND te.semester  = ta.semester
 AND te.year      = ta.year
JOIN student s
  ON s.ID = ta.ID
GROUP BY i.name, s.name
HAVING COUNT(*) >= 2;