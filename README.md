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

## Ce que montrent les résultats

Les sorties complètes sont dans `resultats/`.

**MongoDB**
- Deux documents d'une même collection peuvent avoir des champs différents : il n'y a pas de schéma imposé.
- Le même contenu peut être inséré deux fois, chaque copie reçoit son propre `_id`. Réutiliser un `_id` existant est refusé (erreur E11000, clé dupliquée).
- `find({skill: /Java/})` joue le rôle de `LIKE '%Java%'` en SQL, et `{age: {$lt: 26}}` celui de `age < 26`. Combinés dans un même filtre, ils ne renvoient que Julia.

**Cassandra**
- Les colonnes non renseignées s'affichent `null`, mais Cassandra ne les stocke pas : elles ne coûtent rien en place.
- `DELETE student_fees FROM student WHERE ...` efface une seule cellule, la ligne reste.
- Les requêtes filtrent sur la clé primaire : c'est elle qui décide sur quel noeud se trouve la donnée.

**Redis**
- `SET` sur une clé existante écrase l'ancienne valeur sans avertissement.
- Après `SETBIT` sur les bits 0 à 3, l'octet stocké vaut `1011 0000`, soit `0xB0`, et `BITCOUNT` renvoie 3.

**Neo4j**
- Le graphe final contient 5 noeuds (1 Topic, 3 Person, 1 Company) et aucun doublon.
- `DETACH DELETE` est nécessaire : Neo4j refuse de supprimer un noeud encore relié.

## Choix techniques

- **Compte MongoDB** : l'image officielle ne lit que `MONGO_INITDB_ROOT_USERNAME` et `MONGO_INITDB_ROOT_PASSWORD`. Le script attend qu'une connexion authentifiée réussisse, car au premier démarrage le serveur répond avant que le compte soit créé.
- **Méthodes MongoDB actuelles** : `deleteMany({})` plutôt que `remove({})`, dépréciée. L'ObjectId de John est récupéré avec `findOne` au lieu d'être recopié à la main.
- **Relations Neo4j** : une variable Cypher n'existe que dans sa requête. Pour relier deux noeuds déjà créés, on les retrouve avec `MATCH` puis on crée la relation ; refaire un `CREATE` du motif entier créerait des noeuds en double. Jessica a reçu une propriété `name` pour pouvoir être retrouvée.
- **Scripts relançables** : chaque script efface d'abord les données de l'exécution précédente.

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
