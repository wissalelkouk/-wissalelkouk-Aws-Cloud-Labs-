# Lab 00 - Discover AWS Locally with LocalStack

## Overview
Ce laboratoire vous apprend à utiliser LocalStack pour simuler les services AWS localement.

## Learning Objectives
- Expliquer ce qu'est LocalStack et pourquoi il existe
- Installer et démarrer LocalStack sur votre machine
- Configurer l'AWS CLI pour communiquer avec LocalStack au lieu du vrai AWS
- Interagir avec trois services AWS principaux (S3, IAM, SQS) entièrement hors ligne
- Comprendre comment LocalStack s'intègre dans un workflow DevOps professionnel

## Prerequisites
- Docker installé et en cours d'exécution
- Python 3.8+
- AWS CLI

## Scenario - Le Café
Vous venez de rejoindre Le Café, une chaîne de cafés en pleine croissance qui déplace son infrastructure vers AWS.

## Installation Steps

### Step 1 - Install Docker
```bash
# Verify Docker is installed and the daemon is running
docker --version
docker ps
```

Si `docker ps` retourne une erreur, démarrez Docker Desktop (macOS/Windows) ou exécutez `sudo systemctl start docker` (Linux).

### Step 2 - Install LocalStack CLI
```bash
# Install the CLI globally via pip
pip install localstack

# Confirm the installation
localstack --version
```

### Step 3 - Install awslocal
```bash
pip install awscli-local

# Verify installation
awslocal --version
```

## Commands Reference
- `localstack start` - Démarre LocalStack
- `awslocal` - Wrapper AWS CLI pour LocalStack (ajoute automatiquement --endpoint-url http://localhost:4566)

## Next Steps
Continuez avec les étapes de configuration et d'utilisation des services AWS dans le laboratoire.

---

## Questions de Réflexion - Réponses

### 1. Stockage éphémère vs persistant

**Question**: LocalStack stocke les ressources en mémoire par défaut. Quels sont les compromis entre le stockage éphémère et persistant?

**Réponse**: 
- **Éphémère**: Propreté, performance, simplicité, mais perte de données au redémarrage
- **Persistant**: Continuité, développement rapide, mais risque de pollution et conflits
- **Recommandation**: Approche hybride - éphémère pour tests automatisés, persistant pour développement manuel

### 2. Sécurité des credentials

**Question**: Que se passerait-il si un développeur utilise `aws` au lieu de `awslocal` contre le vrai AWS par erreur?

**Risques**: Destruction de ressources, coûts explosifs, exposition de données, modifications critiques

**Prévention**:
- Profils AWS distincts et vérification automatique
- Alix bash de sécurité
- Variables d'environnement de protection
- Scripts de pré-commit Git
- Documentation et formation obligatoire

### 3. Design SQS ReceiptHandle

**Question**: Pourquoi SQS utilise-t-il ReceiptHandle au lieu de MessageID pour supprimer un message?

**Réponse**: 
- **Concurrence**: Plusieurs consumers peuvent recevoir le même message simultanément
- **Isolation**: Chaque consumer a son propre "ticket" de suppression
- **Sécurité**: Empêche un consumer de supprimer les messages des autres
- **Timeout**: Gère automatiquement la visibilité et dead letters

**Pattern**: Ticket de validation -> Process -> Validate -> Expire

---

## Références Additionnelles

- [Réponses complètes des questions de réflexion](reflection-answers.md)
- [Résumé complet du Lab 00](lab-00-complete.md)
- [Inspection LocalStack Internals](localstack-internals.md)
