# Kadea Chat - Base de données PostgreSQL

## Présentation
Kadea Chat est une application de messagerie instantanée conçue pour permettre aux utilisateurs d'échanger des messages au sein de conversations privées ou de groupes de travail. Ce dépôt contient toute la modélisation et les scripts de la base de données relationnelle associée.

## Technologies utilisées
- **PostgreSQL** : Système de gestion de base de données relationnelle.
- **pgAdmin** : Outil d'administration et de test pour PostgreSQL.
- **Draw.io** : Outil de conception pour les schémas de modélisation.
- **SQL** : Langage de définition et de manipulation des données.

## Modélisation
La base de données repose sur 5 entités principales :
1. **Users** : Gère les profils des utilisateurs de la plateforme (username, email, mot de passe hashé, avatar).
2. **Conversations** : Représente les espaces d'échanges, qu'ils soient de type privé (`private`) ou de groupe (`group`).
3. **Conversation_Participants** : Table de liaison matérialisant la relation Many-to-Many entre les utilisateurs et les conversations.
4. **Messages** : Contient le contenu textuel des messages envoyés au sein des conversations, rattachés à un expéditeur.
5. **Message_Status** : Assure le suivi de l'état de lecture/livraison des messages pour chaque utilisateur.

## Lien Draw.io
[Accéder au fichier Draw.io en lecture seule](https://app.diagrams.net/#G--VOTRE_LIEN_DRAW_IO--) *(Remplacez ce lien par le vôtre)*

## Structure du fichier Draw.io
Le fichier de modélisation contient obligatoirement trois onglets :
- **Onglet 1 — Dictionnaire de données** : Description détaillée de chaque table, attribut, type et contrainte.
- **Onglet 2 — MCD (Modèle Conceptuel de Données)** : Représentation des entités, de leurs associations et des cardinalités.
- **Onglet 3 — MLD (Modèle Logique de Données)** : Traduction relationnelle avec les tables, clés primaires et clés étrangères.

## Installation et Utilisation
Pour créer et tester la base de données localement :
1. Ouvrez **pgAdmin** ou votre terminal PostgreSQL.
2. Créez la base de données en exécutant la commande :
   ```sql
   CREATE DATABASE kadea_chat;