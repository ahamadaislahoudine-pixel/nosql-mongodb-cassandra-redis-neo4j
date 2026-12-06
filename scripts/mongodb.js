// TP NoSQL - Partie 1 : MongoDB (base orientée documents)
//
// Exécution (depuis la racine du projet) :
//   docker exec mongo-demo mongosh --quiet -u mongoadmin -p LikeAndSubscribe \
//       --authenticationDatabase admin --file /scripts/mongodb.js
//
// Dans un fichier, les raccourcis interactifs "use ..." et "show collections"
// ne sont pas disponibles : on utilise leurs équivalents en JavaScript.

function titre(q, texte) {
  print("\n--- " + q + " : " + texte);
}

// Q1. Choisir (et créer à la volée) la base myNewDB.
//     Équivalent de "use myNewDB" en mode interactif.
titre("Q1", "use myNewDB");
db = db.getSiblingDB("myNewDB");
print("Base courante : " + db.getName());

// On repart d'une collection vide pour que le script puisse être relancé.
db.firstCollection.drop();

// Q2. Créer la collection.
titre("Q2", "createCollection");
db.createCollection("firstCollection");

// Q3. Premier document. MongoDB ajoute automatiquement un champ _id (ObjectId).
titre("Q3", "insertOne John");
printjson(db.firstCollection.insertOne({ name: "John", age: 26, skill: "MongoDB" }));

// Q4. Vérifier l'insertion et lister les collections ("show collections").
titre("Q4", "find() et liste des collections");
printjson(db.firstCollection.find().toArray());
printjson(db.getCollectionNames());

// Q5. Deuxième document avec un _id choisi (19) et un champ en plus (company).
//     Il n'a pas la même structure que le premier : MongoDB l'accepte car
//     une collection n'impose pas de schéma.
titre("Q5", "insertOne Peter avec _id = 19");
printjson(db.firstCollection.insertOne({
  _id: 19, name: "Peter", age: 28, skill: "HBase", company: "TheBigData"
}));

// Q6. Peut-on insérer deux fois le même document ?
//     Oui, si on ne fixe pas _id : chaque copie reçoit un ObjectId différent.
//     Non, si on réutilise le même _id : erreur de clé dupliquée (E11000).
titre("Q6", "doublons");
db.firstCollection.insertOne({ name: "Test", age: 99 });
db.firstCollection.insertOne({ name: "Test", age: 99 });
print("Copies de 'Test' : " + db.firstCollection.countDocuments({ name: "Test" }));
try {
  db.firstCollection.insertOne({ _id: 19, name: "Copie de Peter" });
} catch (e) {
  print("Insertion refusée avec le même _id : " + e.message);
}
// On retire les documents de test pour garder les données de l'énoncé.
db.firstCollection.deleteMany({ name: "Test" });

// Q7. Insérer trois documents d'un coup.
//     Edward n'a pas de société : on n'écrit pas le champ plutôt que de mettre "".
titre("Q7", "insertMany");
printjson(db.firstCollection.insertMany([
  { name: "Edward", age: 31, skill: "Java, MongoDB, Python", country: "USA" },
  { name: "Mary",   age: 24, skill: "Python", company: "TheBigData", country: "Italy" },
  { name: "Julia",  age: 25, skill: "Java, HBase, Python", company: "SaveTheWorld", country: "France" }
]));

// Q8. Renommer John en Jane.
//     L'énoncé demande de recopier l'ObjectId à la main ; ici on le récupère
//     avec findOne pour que le script marche à chaque exécution.
titre("Q8", "updateOne John -> Jane");
const john = db.firstCollection.findOne({ name: "John" });
print("ObjectId de John : " + john._id);
printjson(db.firstCollection.updateOne({ _id: john._id }, { $set: { name: "Jane" } }));

// Q9. Expression régulière : documents dont le champ skill contient "Java"
//     (équivalent SQL : WHERE skill LIKE '%Java%').
titre("Q9", "skill contient Java");
printjson(db.firstCollection.find({ skill: /.*Java.*/ }).toArray());

// Q10. $lt = "less than" : âge strictement inférieur à 26.
titre("Q10", "age < 26");
printjson(db.firstCollection.find({ age: { $lt: 26 } }).toArray());

// Q11. Les deux conditions à la fois. Deux écritures équivalentes :
//      - un seul objet filtre (le ET est implicite) ;
//      - l'opérateur $and explicite.
//      Résultat attendu : Julia (Java, 25 ans).
titre("Q11", "Java ET age < 26");
printjson(db.firstCollection.find({ skill: /Java/, age: { $lt: 26 } }).toArray());
printjson(db.firstCollection.find({ $and: [{ skill: /Java/ }, { age: { $lt: 26 } }] }).toArray());

// Q12. Supprimer le document d'_id 19 (Peter).
titre("Q12", "deleteOne _id = 19");
try {
  printjson(db.firstCollection.deleteOne({ _id: 19 }));
} catch (e) {
  print(e);
}

// Q13. Vider la collection.
//      Le corrigé utilise remove({}), qui est déprécié : on utilise deleteMany({}).
titre("Q13", "deleteMany({})");
printjson(db.firstCollection.deleteMany({}));
print("Documents restants : " + db.firstCollection.countDocuments());

// Q14. Supprimer la collection elle-même.
titre("Q14", "drop");
print("Collection supprimée : " + db.firstCollection.drop());
printjson(db.getCollectionNames());

// Q15. Quitter le shell.
titre("Q15", "quit");
quit();
