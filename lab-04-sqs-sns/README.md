# Lab 04 - SQS & SNS: Messaging and Event-Driven Architecture

## Overview
Ce laboratoire vous apprend à construire une architecture événementielle avec SQS et SNS.

## Learning Objectives
- Expliquer ce qu'est une file de messages et pourquoi les systèmes distribués en ont besoin
- Distinguer entre les queues SQS standard et FIFO et savoir quand utiliser chacune
- Envoyer, recevoir et supprimer des messages d'une queue SQS via CLI
- Expliquer ce qu'est un topic pub/sub et comment SNS implémente ce pattern
- Créer un topic SNS, abonner plusieurs endpoints et publier des messages
- Connecter SQS et SNS pour qu'un seul événement se distribue à plusieurs consommateurs
- Reconnaître les problèmes architecturaux que le messaging résout et ceux qu'il introduit

## Prerequisites
- Labs 00-03 complétés
- LocalStack en cours d'exécution
- awslocal configuré

## Scenario - Le Café's Growing Order Pipeline
Le Café a maintenant plusieurs systèmes qui s'intéressent aux nouvelles commandes clients.

## Architecture - Le Café's Fan-Out Order Pipeline
```
[Order Event] -> [SNS Topic] -> [Kitchen SQS Queue]
                              -> [Inventory SQS Queue]
                              -> [Analytics SQS Queue]
                              -> [Manager Alert (Email)]
```

## Key Concepts

### Why Distributed Systems Need Messaging
- **Découplage**: Les producteurs et consommateurs n'ont pas besoin de connaître leur existence
- **Résilience**: Si un consommateur tombe en panne, les messages sont conservés
- **Scalabilité**: Plusieurs consommateurs peuvent traiter les messages en parallèle
- **Asynchronicité**: Pas d'attente de réponse immédiate

### SQS vs SNS
- **SQS (Simple Queue Service)**: File d'attente pour un-to-un ou un-to-plusieurs (pull)
- **SNS (Simple Notification Service)**: Topic pub/sub pour diffusion (push)

## Queue Types
- **Standard Queue**: Au moins une fois livraison, ordre non garanti
- **FIFO Queue**: Exactement une fois livraison, ordre strict préservé

## Prochaines Étapes
Création de queues, configuration SNS, abonnements et test du pipeline complet.
