# Lab 01 - IAM: Identity and Access Management

## Overview
Ce laboratoire vous apprend à gérer les identités et les accès dans AWS en utilisant LocalStack.

## Learning Objectives
- Expliquer la différence entre IAM users, groups, roles, et policies
- Créer une structure d'accès basée sur les rôles pour une petite organisation
- Écrire une politique IAM personnalisée en JSON et comprendre chaque champ
- Attacher des politiques aux groupes plutôt qu'aux utilisateurs individuels (meilleure pratique)
- Assumer un rôle IAM et comprendre ce que cela signifie pour la sécurité des applications
- Reconnaître les configurations IAM incorrectes qui mènent à des incidents de sécurité

## Prerequisites
- Lab 00 complété
- LocalStack en cours d'exécution
- awslocal configuré

## Scenario - Le Café Goes Cloudy
Le Café est en pleine croissance et a besoin d'une structure IAM appropriée pour gérer les accès.

## Key Concepts - IAM Mental Model
- **Users**: Entités humaines ou applications qui ont besoin d'accéder aux ressources AWS
- **Groups**: Collections d'utilisateurs avec des besoins d'accès similaires
- **Roles**: Entités temporaires que les applications ou services peuvent assumer
- **Policies**: Documents JSON qui définissent les permissions

## Part 1 - Create the Users

### Step 1 - Start LocalStack and Verify It Is Ready
```bash
localstack start -d
localstack status services

# Make sure you are using the localstack profile
export AWS_PROFILE=localstack
```

### Step 2 - Create the Human Users
Nous allons créer trois utilisateurs représentant les employés du Le Café:

```bash
# Alice is a developer
awslocal iam create-user --user-name alice

# Bob is also a developer
awslocal iam create-user --user-name bob

# Charlie is from the operations team
awslocal iam create-user --user-name charlie

# Verify all three users were created
awslocal iam list-users
```

### Key Concept - ARN (Amazon Resource Name)
Chaque utilisateur a un ARN unique:
`arn:aws:service:region:account-id:resource-type/resource-name`

Les ARNs sont utilisés constamment dans les politiques IAM.

## Next Steps
Continuez avec la création des groupes et des politiques dans les prochaines sections.
