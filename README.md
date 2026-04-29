# AWS Cloud Services Labs - Le Café Series

## Overview
Ce projet contient les 5 laboratoires AWS Cloud Services du cours Teknolabs, basés sur le scénario de "Le Café", une chaîne de cafés en pleine croissance migrant vers AWS.

## Structure des Labs

### Lab 00 - LocalStack Introduction
- **Objectif**: Découvrir AWS localement avec LocalStack
- **Services**: S3, IAM, SQS
- **Durée**: ~60 minutes
- **Contenu**: Installation Docker, configuration awslocal, premières ressources AWS

### Lab 01 - IAM: Identity and Access Management
- **Objectif**: Gérer les identités et permissions AWS
- **Services**: IAM Users, Groups, Roles, Policies
- **Durée**: ~75 minutes
- **Contenu**: Structure IAM basée sur les rôles, politiques personnalisées JSON

### Lab 02 - S3: Object Storage and Lifecycle Management
- **Objectif**: Stockage d'objets et gestion du cycle de vie
- **Services**: S3 Buckets, Versioning, Lifecycle Rules, Static Website
- **Durée**: ~80 minutes
- **Contenu**: Buckets multiples, politiques de sécurité, hébergement web

### Lab 03 - EC2: Compute, Key Pairs, and Security Groups
- **Objectif**: Provisionner des machines virtuelles
- **Services**: EC2, Key Pairs, Security Groups, Instance Profiles
- **Durée**: ~90 minutes
- **Contenu**: AMIs, types d'instances, SSH, firewall virtuel

### Lab 04 - SQS & SNS: Messaging and Event-Driven Architecture
- **Objectif**: Architecture événementielle et messaging
- **Services**: SQS (Standard/FIFO), SNS, Fan-Out Pattern
- **Durée**: ~90 minutes
- **Contenu**: Files d'attente, topics pub/sub, pipeline fan-out

### Lab 05 - CloudFormation: Infrastructure as Code
- **Objectif**: Automatiser la provision d'infrastructure
- **Services**: CloudFormation, Templates YAML/JSON
- **Durée**: ~100 minutes
- **Contenu**: Templates déclaratifs, déploiement, mises à jour, IaC

## Prerequisites Communs
- Docker installé et fonctionnel
- Python 3.8+
- AWS CLI
- LocalStack CLI
- awslocal wrapper

## Scénario Global - Le Café
Une chaîne de cafés qui:
1. Commence avec des ressources locales (Lab 00)
2. Met en place la sécurité et les accès (Lab 01)
3. Stocke ses assets et données (Lab 02)
4. Déploie son application (Lab 03)
5. Met en place le messaging asynchrone (Lab 04)
6. Automatise toute l'infrastructure (Lab 05)

## Ordre Recommandé
Suivez les labs dans l'ordre numérique (00-05) car chaque lab construit sur les précédents.

## Installation Initiale
```bash
# Installer les prérequis
pip install localstack awscli-local

# Démarrer LocalStack
localstack start -d

# Configurer le profil AWS
export AWS_PROFILE=localstack
```

## Notes
- Tous les labs utilisent LocalStack pour simuler AWS localement
- Aucun coût AWS réel n'est engagé
- Les commandes utilisent `awslocal` au lieu de `aws`
- L'infrastructure est créée dans des conteneurs Docker locaux
