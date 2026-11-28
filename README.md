# Lab 4 : Opérations CRUD avancées

## Objectif

L'objectif principal de ce lab est de passer des simples requêtes de lecture
à des opérations d'écriture complexes, en respectant les contraintes
d'intégrité et en gérant efficacement les transactions afin de :

- Maîtriser les commandes `INSERT`, `UPDATE` et `DELETE` dans des contextes réels.
- Comprendre et appliquer les contraintes d'intégrité référentielle (clés étrangères).
- Gérer les cycles de vie des transactions : `COMMIT`, `ROLLBACK` et niveaux d'isolation.
- Optimiser les performances lors des opérations massives de données.
- Diagnostiquer et résoudre les erreurs courantes liées aux conflits de concurrence.

## Environnement

- SGBD : MySQL 8.0
- Base de données : `bibliotheque`

## Prérequis

Vérification que la base de données `bibliotheque` est initialisée avec les
tables `AUTEUR`,`OUVRAGE`, `ABONNE` et `EMPRUNT`.

## Contenu du dépôt

- fichier:lab4.sql : Les points abordés dans le lab (CRUD, contraintes, transactions, niveaux d'isolation) .
- fichier:lab4_exercice1.sql : Exercice 1 : Gestion d'un emprunt complet .
- fichier:lab4_exercice2.sql : Exercice 2 : Retour d'un livre .
- les fichier: capture de 1.png  à 5.png : Captures d'écran de l'exécution.


![Capture 5](5.png)
