# Lab 05 - Infrastructure as Code: CloudFormation

## Overview
Ce laboratoire vous apprend à automatiser la provision d'infrastructure avec CloudFormation.

## Learning Objectives
- Expliquer ce qu'est l'Infrastructure as Code et pourquoi c'est une pierre angulaire du DevOps moderne
- Comprendre la structure d'un template CloudFormation et comment ses sections sont liées
- Écrire un template CloudFormation complet définissant IAM, S3, SQS et SNS
- Déployer, mettre à jour et supprimer une stack CloudFormation via CLI
- Utiliser parameters, outputs et fonctions intrinsèques pour écrire des templates réutilisables
- Comprendre comment CloudFormation gère automatiquement les dépendances entre ressources
- Reconnaître les avantages opérationnels de l'IaC par rapport à la provision manuelle

## Prerequisites
- Labs 00-04 complétés
- LocalStack en cours d'exécution
- awslocal configuré

## Scenario - Le Café Grows Up
Vous avez construit l'infrastructure cloud de Le Café entièrement manuellement - commandes CLI une par une, copier-coller d'IDs entre étapes, et mémoriser l'ordre de suppression correct.

## Key Concept - What Infrastructure as Code Really Means

### CloudFormation's Declarative Model
- **Déclaratif**: Vous décrivez l'état final désiré, pas comment y arriver
- **Idempotent**: Plusieurs exécutions produisent le même résultat
- **Versionnable**: L'infrastructure est dans Git comme le code applicatif
- **Réutilisable**: Templates paramétrables pour différents environnements

## Anatomy of a CloudFormation Template
```yaml
AWSTemplateFormatVersion: '2010-09-09'
Description: 'Le Café Infrastructure Stack'

Parameters:   # Variables d'entrée
Mappings:     # Mappages statiques
Conditions:   # Logique conditionnelle
Resources:    # Définition des ressources AWS
Outputs:      # Valeurs de sortie
```

## Architecture - The Complete Le Café Stack
```
CloudFormation Stack
  |- IAM Users, Groups, Roles, Policies
  |- S3 Buckets (assets, logs, website)
  |- SQS Queues (orders, kitchen, inventory)
  |- SNS Topic (order-events)
  |- EC2 Instance (application server)
```

## Benefits of IaC
- **Reproductibilité**: Environnements identiques à chaque déploiement
- **Audit**: Chaque changement est tracé dans Git
- **Collaboration**: Code review sur l'infrastructure
- **Automatisation**: CI/CD pour l'infrastructure

## Prochaines Étapes
Création du template, déploiement, mises à jour et gestion du cycle de vie de la stack.
