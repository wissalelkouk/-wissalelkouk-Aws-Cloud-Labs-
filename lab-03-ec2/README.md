# Lab 03 - EC2: Compute, Key Pairs, and Security Groups

## Overview
Ce laboratoire vous apprend à provisionner et gérer des machines virtuelles EC2.

## Learning Objectives
- Expliquer ce qu'est EC2 et comment les VM sont provisionnées dans AWS
- Comprendre la relation entre AMIs, types d'instances et key pairs
- Créer et gérer une key pair pour un accès SSH sécurisé
- Concevoir un security group comme firewall virtuel avec règles inbound/outbound
- Lancer une instance EC2 et attacher le rôle IAM créé dans le Lab 01
- Décrire le cycle de vie d'une instance EC2: pending, running, stopping, terminated
- Connecter les trois laboratoires en une stack applicative cohérente

## Prerequisites
- Labs 00, 01 et 02 complétés
- LocalStack en cours d'exécution
- awslocal configuré

## Scenario - Le Café Needs a Server
L'application de commande de Le Café a dépassé son environnement de développement local et a besoin d'un serveur dédié.

## Key Concept - What EC2 Actually Is
EC2 (Elastic Compute Cloud) fournit des machines virtuelles scalables dans le cloud AWS:
- **AMI (Amazon Machine Image)**: Template avec OS et logiciel préinstallé
- **Instance Type**: Configuration CPU/RAM (t2.micro, m5.large, etc.)
- **Key Pair**: Clé SSH pour l'accès sécurisé aux instances
- **Security Group**: Firewall virtuel contrôlant le trafic réseau
- **Instance Profile**: Rôle IAM pour les permissions de l'instance

## Architecture Complète
```
[Application] -> [EC2 Instance] -> [S3 Assets]
                    -> [SQS Orders]
                    -> [IAM Role]
```

## Prochaines Étapes
Création des paires de clés, configuration des security groups, lancement d'instance et intégration complète.
