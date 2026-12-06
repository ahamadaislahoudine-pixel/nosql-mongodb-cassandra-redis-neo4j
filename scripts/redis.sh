#!/bin/sh
# TP NoSQL - Partie 3 : Redis (base clé-valeur)
#
# Exécution (depuis la racine du projet) :
#   docker exec redis-demo sh /scripts/redis.sh
#
# redis-cli ne gère pas les commentaires dans un fichier de commandes,
# donc on passe par un petit script shell : chaque commande est affichée
# avant son résultat.

r() {
  echo "> $*"
  redis-cli "$@"
}

# On vide la base de démonstration pour partir de zéro.
redis-cli FLUSHDB > /dev/null

echo "--- Q1 : créer le couple (mykey, myvalue)"
r SET mykey myvalue

echo "--- Q2 : lire la valeur"
r GET mykey

echo "--- Q3 : réécrire la même clé"
# SET écrase l'ancienne valeur sans avertissement.
r SET mykey nouvelleValeur
r GET mykey

echo "--- Q4 : trois couples en une commande"
r MSET k1 firstValue k2 secondValue k3 thirdValue

echo "--- Q5 : deux valeurs en une commande"
r MGET k1 k2

echo "--- Q6 : lister les clés"
# KEYS * suffit ici ; sur une vraie base on préfère SCAN, qui ne bloque pas le serveur.
r KEYS '*'

echo "--- Q7 : supprimer k1 et k3"
# Le corrigé écrit "del k1 k2", ce qui ne correspond pas à la question.
r DEL k1 k3
r KEYS '*'

echo "--- Q8 : stocker le demi-octet 1011 comme bitmap"
# Un bitmap Redis est une chaîne dont on manipule les bits un par un.
# Le bit 0 est le bit de poids fort du premier octet.
r SETBIT hbyte 0 1
r SETBIT hbyte 1 0
r SETBIT hbyte 2 1
r SETBIT hbyte 3 1
# Vérifications : nombre de bits à 1 (3), lecture bit par bit, octet complet.
r BITCOUNT hbyte
for i in 0 1 2 3; do r GETBIT hbyte "$i"; done
# L'octet stocké vaut 1011 0000 en binaire, soit 0xB0.
# --no-raw affiche "\xb0" au lieu d'un caractère illisible.
echo "> GET hbyte"
redis-cli --no-raw GET hbyte

echo "--- Q9 : quit"
# Rien à faire : chaque appel à redis-cli se termine tout seul.
