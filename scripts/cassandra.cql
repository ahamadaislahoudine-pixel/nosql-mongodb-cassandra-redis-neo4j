-- TP NoSQL - Partie 2 : Cassandra (base orientée colonnes)
--
-- Exécution (depuis la racine du projet) :
--   docker exec cassandra cqlsh -f /scripts/cassandra.cql
--
-- Le CQL ressemble beaucoup au SQL, mais le modèle est différent :
-- les données sont réparties entre les noeuds selon la clé primaire,
-- il n'y a pas de jointures et un WHERE doit en général porter sur la clé.

-- On supprime le keyspace s'il existe déjà, pour pouvoir relancer le script.
DROP KEYSPACE IF EXISTS bigdata;

-- Q1. Un keyspace joue le rôle d'une base de données.
--     SimpleStrategy + facteur de réplication 1 : une seule copie de chaque
--     donnée, suffisant pour un seul noeud (en production on met 3).
CREATE KEYSPACE bigdata
  WITH replication = {'class': 'SimpleStrategy', 'replication_factor': 1};

-- Q2. Vérifier que le keyspace existe.
DESCRIBE KEYSPACES;

-- Q3. Se placer dans le keyspace.
USE bigdata;

-- Q4. Table student, clé primaire student_id.
--     int = entier 32 bits ; varint = entier de taille arbitraire.
CREATE TABLE student (
  student_id    int PRIMARY KEY,
  student_name  text,
  student_city  text,
  student_fees  varint,
  student_phone varint
);

-- Q5. Insérer les trois étudiants (seulement 3 colonnes sur 5 sont remplies).
INSERT INTO student (student_id, student_fees, student_name) VALUES (1, 5000, 'Alice');
INSERT INTO student (student_id, student_fees, student_name) VALUES (2, 3000, 'Bob');
INSERT INTO student (student_id, student_fees, student_name) VALUES (3, 2000, 'Christopher');

-- Q6. Vérifier l'insertion.
SELECT * FROM student;

-- Q7. Les colonnes non renseignées (student_city, student_phone) s'affichent "null".
--     En réalité Cassandra ne stocke rien pour elles : une colonne absente ne prend
--     pas de place sur le disque.

-- Q8. Nom de l'étudiant d'identifiant 2 (filtre sur la clé primaire).
SELECT student_name FROM student WHERE student_id = 2;

-- Q9. Nouveaux frais pour l'étudiant 3.
UPDATE student SET student_fees = 2500 WHERE student_id = 3;

-- Q10. Supprimer uniquement la valeur student_fees de l'étudiant 1
--      (la ligne reste, seule cette cellule devient null).
DELETE student_fees FROM student WHERE student_id = 1;

-- Contrôle de Q9 et Q10.
SELECT * FROM student;

-- Q11. Ajouter une colonne. Aucune réécriture des lignes existantes n'est nécessaire.
ALTER TABLE student ADD student_email text;
SELECT * FROM student;

-- Q12. Supprimer la table.
DROP TABLE student;

-- Q13. Vérifier que la table n'existe plus (la liste doit être vide).
DESCRIBE TABLES;

-- Q14. Supprimer le keyspace.
DROP KEYSPACE bigdata;
DESCRIBE KEYSPACES;
