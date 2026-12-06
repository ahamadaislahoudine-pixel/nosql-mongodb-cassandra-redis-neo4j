#!/usr/bin/env bash
# Lance les 4 bases, exécute les scripts du TP et enregistre les sorties
# dans le dossier resultats/.
#
# Usage (Docker Desktop doit être ouvert) :
#   bash run_all.sh            # toutes les bases
#   bash run_all.sh mongo      # une seule base : mongo, cassandra, redis ou neo4j

set -euo pipefail
cd "$(dirname "$0")"
mkdir -p resultats

# Attend qu'une commande réussisse (une base met du temps à démarrer).
attendre() {
  local nom="$1"; shift
  echo "Attente de $nom..."
  for _ in $(seq 1 60); do
    if "$@" > /dev/null 2>&1; then
      echo "$nom est prêt."
      return 0
    fi
    sleep 5
  done
  echo "$nom ne répond pas après 5 minutes." >&2
  exit 1
}

lancer_mongo() {
  docker compose up -d mongo
  # Au premier démarrage, Mongo répond avant d'avoir créé le compte admin :
  # on attend donc qu'une connexion AVEC identifiants réussisse.
  attendre "MongoDB" docker exec mongo-demo mongosh --quiet -u mongoadmin -p LikeAndSubscribe \
    --authenticationDatabase admin --eval "db.runCommand({ping: 1})"
  docker exec mongo-demo mongosh --quiet -u mongoadmin -p LikeAndSubscribe \
    --authenticationDatabase admin --file /scripts/mongodb.js | tee resultats/mongodb.txt
}

lancer_cassandra() {
  docker compose up -d cassandra
  # Cassandra est la plus lente : souvent 1 à 2 minutes.
  attendre "Cassandra" docker exec cassandra cqlsh -e "DESCRIBE KEYSPACES"
  docker exec cassandra cqlsh -f /scripts/cassandra.cql | tee resultats/cassandra.txt
}

lancer_redis() {
  docker compose up -d redis
  attendre "Redis" docker exec redis-demo redis-cli PING
  docker exec redis-demo sh /scripts/redis.sh | tee resultats/redis.txt
}

lancer_neo4j() {
  docker compose up -d neo4j
  attendre "Neo4j" docker exec neo4j-demo cypher-shell "RETURN 1;"
  docker exec neo4j-demo cypher-shell --format plain -f /scripts/neo4j.cypher | tee resultats/neo4j.txt
}

case "${1:-all}" in
  mongo)     lancer_mongo ;;
  cassandra) lancer_cassandra ;;
  redis)     lancer_redis ;;
  neo4j)     lancer_neo4j ;;
  all)       lancer_mongo; lancer_cassandra; lancer_redis; lancer_neo4j ;;
  *)         echo "Argument inconnu : $1 (mongo, cassandra, redis, neo4j)"; exit 1 ;;
esac

echo
echo "Terminé. Sorties enregistrées dans resultats/."
echo "Pour tout arrêter : docker compose down"
