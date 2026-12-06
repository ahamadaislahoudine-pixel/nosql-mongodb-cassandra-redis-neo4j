// TP NoSQL - Partie 4 : Neo4j (base orientée graphe)
//
// Exécution (depuis la racine du projet) :
//   docker exec neo4j-demo cypher-shell -f /scripts/neo4j.cypher
//
// Important : une variable Cypher (michael, bigdata...) n'existe que dans
// la requête où elle est écrite. Pour relier deux noeuds déjà créés, il faut
// d'abord les retrouver avec MATCH. Le corrigé refait un CREATE complet aux
// questions 4 et 5, ce qui crée en réalité des copies de Michael, de Jessica
// et du Topic. Ici on utilise MATCH pour garder un seul noeud par entité.

// On vide le graphe pour pouvoir relancer le script.
MATCH (n) DETACH DELETE n;

// Q1. Noeud de label Topic.
CREATE (bigdata:Topic)
RETURN bigdata;

// Q2. Noeud Person avec deux propriétés.
CREATE (michael:Person {name: 'Michael', title: 'Expert'})
RETURN michael;

// Q3. Noeud Person pour Jessica.
// On ajoute la propriété name, sinon il serait impossible de retrouver ce
// noeud parmi les autres Person à la question 5.
CREATE (jessica:Person {name: 'Jessica'})
RETURN jessica;

// Q4. Relation LIKES (variable rel) de Michael vers le Topic.
MATCH (michael:Person {name: 'Michael'}), (bigdata:Topic)
CREATE (michael)-[rel:LIKES]->(bigdata)
RETURN rel;

// Q5. Relation KNOWS de Michael vers Jessica.
MATCH (michael:Person {name: 'Michael'}), (jessica:Person {name: 'Jessica'})
CREATE (michael)-[k:KNOWS]->(jessica)
RETURN k;

// Q6. Deux noeuds et leur relation dans un seul motif (pattern).
CREATE (jenn:Person {name: 'Jennifer'})-[:WORKS_FOR]->(tbc:Company {name: 'TheBigCompany'});

// Q7. Tous les noeuds (on doit en trouver 5 : 1 Topic, 3 Person, 1 Company).
MATCH (n)
RETURN labels(n) AS labels, n.name AS name;

// Q8. Les noeuds Person.
MATCH (p:Person)
RETURN p;

// Q9. Les Person dont le titre est 'Expert'.
MATCH (p:Person {title: 'Expert'})
RETURN p;

// Q10. L'entreprise de Jennifer.
MATCH (:Person {name: 'Jennifer'})-[:WORKS_FOR]->(c:Company)
RETURN c.name AS entreprise;

// Q11. Type de la relation entre Michael et le Topic (réponse : LIKES).
MATCH (:Person {name: 'Michael'})-[r]->(:Topic)
RETURN type(r) AS type_relation;

// Q12. Tout supprimer. DETACH supprime d'abord les relations,
// sinon Neo4j refuse d'effacer un noeud encore relié.
MATCH (n)
DETACH DELETE n;

// Contrôle : le graphe doit être vide.
MATCH (n)
RETURN count(n) AS noeuds_restants;
