# Quatre bases NoSQL avec Docker : MongoDB, Cassandra, Redis, Neo4j

Prise en main des quatre grandes familles de bases NoSQL, chacune lancée dans un conteneur Docker et pilotée par un script de commandes commenté.

| Base | Modèle | Langage | Script |
|---|---|---|---|
| MongoDB 7 | documents JSON | API mongosh (JavaScript) | `scripts/mongodb.js` |
| Cassandra 4.1 | colonnes larges, distribuée | CQL | `scripts/cassandra.cql` |
| Redis 7 | clé-valeur en mémoire | commandes redis-cli | `scripts/redis.sh` |
| Neo4j 5 | graphe | Cypher | `scripts/neo4j.cypher` |

Travail réalisé dans le cadre du cours *Big Data Technologies* (Polytech Nice Sophia, 2026-2027).

## Lancer le projet

Prérequis : Docker Desktop ouvert.

```bash
bash run_all.sh            # lance les 4 bases et exécute tous les scripts
bash run_all.sh cassandra  # ou une seule base : mongo, cassandra, redis, neo4j
docker compose down        # arrête et supprime les conteneurs
```

Les sorties sont enregistrées dans `resultats/`. Cassandra met une à deux minutes à démarrer ; le script attend tout seul.

Pour travailler à la main dans un shell :

```bash
docker exec -it mongo-demo mongosh -u mongoadmin -p LikeAndSubscribe --authenticationDatabase admin
docker exec -it cassandra cqlsh
docker exec -it redis-demo redis-cli
docker exec -it neo4j-demo cypher-shell     # ou http://localhost:7474
```

## Ce que font les scripts

**MongoDB** : création d'une base et d'une collection, insertions (`insertOne`, `insertMany`), mise à jour par `_id`, requêtes par expression régulière et par comparaison (`$lt`), suppressions (`deleteOne`, `deleteMany`, `drop`).

**Cassandra** : keyspace avec facteur de réplication 1, table `student`, insertions partielles, `SELECT` sur la clé primaire, `UPDATE`, suppression d'une seule cellule, `ALTER TABLE`, puis nettoyage.

**Redis** : `SET`/`GET`, écrasement d'une valeur, `MSET`/`MGET`, `KEYS`, `DEL`, et un bitmap de 4 bits construit avec `SETBIT`.

**Neo4j** : création de noeuds avec labels et propriétés, relations `LIKES`, `KNOWS`, `WORKS_FOR`, requêtes `MATCH` sur labels, propriétés et types de relations, puis `DETACH DELETE`.

## Réponses aux questions du TP

**MongoDB**
- Q5 : le document de Peter n'a pas la même structure que celui de John (`_id` fixé à la main, champ `company` en plus). MongoDB l'accepte car une collection n'impose pas de schéma.
- Q6 : oui, on peut insérer deux fois le même contenu si `_id` n'est pas fixé, chaque copie reçoit un ObjectId différent. Avec le même `_id`, l'insertion est refusée (erreur E11000, clé dupliquée).
- Q9 : `find({skill: /.*Java.*/})` renvoie les documents dont `skill` contient "Java", comme `LIKE '%Java%'` en SQL. `/Java/` suffit, les `.*` sont inutiles.
- Q10 : `find({age: {$lt: 26}})` renvoie les personnes de moins de 26 ans (strictement).
- Q11 : `find({skill: /Java/, age: {$lt: 26}})` renvoie Julia seule.

**Cassandra**
- Q7 : les colonnes non renseignées s'affichent `null`. Cassandra ne les stocke pas du tout, elles ne coûtent rien en place.
- Q10 : `DELETE student_fees FROM ...` supprime une seule cellule, la ligne reste.

**Redis**
- Q3 : `SET` sur une clé existante écrase l'ancienne valeur sans avertissement.
- Q8 : après les quatre `SETBIT`, l'octet stocké vaut `1011 0000`, soit `0xB0`, et `BITCOUNT` renvoie 3.

**Neo4j**
- Q11 : le type de relation entre Michael et le Topic est `LIKES`.
- Q12 : `DETACH DELETE` est nécessaire, Neo4j refuse de supprimer un noeud encore relié.

## Différences avec l'énoncé et le corrigé

En exécutant le TP, j'ai corrigé quelques points :

1. **Variables Mongo de l'énoncé** : `MONGO_ROOT_USERNAME` n'est pas lu par l'image officielle. Le bon nom est `MONGO_INITDB_ROOT_USERNAME` (même chose pour le mot de passe). Sinon aucun compte n'est créé.
2. **Mongo Q13** : `remove({})` est déprécié, remplacé par `deleteMany({})`.
3. **Redis Q7** : le corrigé supprime `k1 k2` au lieu de `k1 k3`.
4. **Neo4j Q4 et Q5** : le corrigé refait `CREATE (michael:Person {...})-[...]->(...)`, ce qui crée de nouveaux noeuds en double. Une variable Cypher ne vit que dans sa requête : il faut d'abord retrouver les noeuds avec `MATCH`, puis créer la relation.
5. **Neo4j Q3** : j'ai donné un nom à Jessica, sinon on ne peut pas la distinguer des autres `Person` pour créer la relation `KNOWS`.
6. **Mongo Q8** : l'ObjectId de John est récupéré avec `findOne` au lieu d'être recopié à la main, pour que le script fonctionne à chaque exécution.

Tous les scripts commencent par effacer les données de l'exécution précédente : on peut les relancer autant de fois que l'on veut.

## Quel modèle pour quel besoin

| | Point fort | Limite | Cas typique |
|---|---|---|---|
| MongoDB | schéma souple, documents imbriqués | jointures limitées | catalogue produit, profils utilisateurs |
| Cassandra | écritures massives, pas de point unique de panne | requêtes guidées par la clé primaire | séries temporelles, logs, capteurs |
| Redis | très rapide (en mémoire) | données limitées par la RAM | cache, sessions, compteurs, files |
| Neo4j | parcours de relations | moins adapté aux agrégats massifs | réseaux sociaux, recommandation, fraude |

À retenir : en SQL on part du schéma, en NoSQL on part des requêtes que l'application devra faire.

## Structure

```
.
├── docker-compose.yml   # les 4 bases
├── run_all.sh           # lance tout et enregistre les sorties
├── scripts/             # un script commenté par base
└── resultats/           # sorties obtenues
```
