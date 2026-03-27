exo2.sqlDESC section ;
SELECT *
FROM section ;

SELECT * FROM course ;

SELECT title , dept_name FROM course ;

SELECT dept_name, budget FROM department ; 

SELECT name, dept_name FROM instructor ; 

SELECT dept_name, budget
FROM department;

SELECT name, dept_name
FROM instructor;

SELECT name
FROM instructor
WHERE salary > 65000;

SELECT name
FROM instructor
WHERE salary BETWEEN 55000 AND 85000;

SELECT DISTINCT dept_name
FROM instructor;

SELECT name
FROM instructor
WHERE dept_name = 'Comp. Sci.'
  AND salary > 65000;