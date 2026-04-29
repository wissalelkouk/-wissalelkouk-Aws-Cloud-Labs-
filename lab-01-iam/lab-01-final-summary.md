# Lab 01 - IAM: Résumé Final Complet

## Statut: 100% TERMINÉ AVEC SUCCÈS! 

## Architecture IAM Complète - Le Café

### Utilisateurs (3)
```
alice (dbxrhoyuimfnanicmp01) -> cafe-developers -> LeCafe-Developer-S3
bob (n40rtezh0sjeyyijwsjl)   -> cafe-developers -> LeCafe-Developer-S3  
charlie (3sugxmkz1zr6vcckv1dz) -> cafe-operations -> LeCafe-Operations-EC2
```

### Groupes (2)
```
cafe-developers (cnk4kscmyr3c1wh75kyk)
  + Membres: alice, bob
  + Politique: LeCafe-Developer-S3

cafe-operations (1dlc6vk51ggoduv0z0d5)
  + Membres: charlie
  + Politique: LeCafe-Operations-EC2
```

### Politiques (2)
```
LeCafe-Developer-S3 (A4EHBP5JP7FKKQKJDI4HP)
  + S3: GetObject, PutObject, DeleteObject, ListBucket
  + Resources: lecafe-assets bucket

LeCafe-Operations-EC2 (AW9YBJBQYOLFQS6PVTSF5)
  + EC2: DescribeInstances, DescribeImages, DescribeSecurityGroups
  + Resources: * (read-only)
```

### Rôle Service (1)
```
LeCafe-App-Role (AROAQAAAAAAAHYNWDK5SR)
  + Trust: EC2.amazonaws.com peut assumer
  + Permissions: S3 + SQS access
  + Session: 3600 secondes max
  + Dernière utilisation: 2026-04-08T22:13:54.113000Z
```

## Simulation de Rôle Réussie

### Credentials Temporaires Obtenus
```
AccessKeyId: LSIAQAAAAAAAII752QO3
SecretAccessKey: w05T0Z1+dBmXk0n25gkL4jJSD8tvnYHhSxy5YH4c
SessionToken: FQoGZXIvYXdzEBYaDMKug+cn0AA1MuvwpvaZoGBR6JM4U5wbsSzzIaR9ABa20+...
Expiration: 2026-04-08T23:10:10.765000Z
```

### Identity Actuelle
```
UserId: AROAQAAAAAAAHYNWDK5SR:LeCafeAppSession
Arn: arn:aws:sts::000000000000:assumed-role/LeCafe-App-Role/LeCafeAppSession
```

### Permissions Validées
- [x] **S3**: Bucket lecafe-assets accessible
- [x] **SQS**: Queue lecafe-orders accessible  
- [x] **STS**: get-caller-identity montre le rôle assumé

## Commandes Maîtrisées

### Users & Groups
```bash
awslocal iam create-user --user-name alice
awslocal iam create-group --group-name cafe-developers
awslocal iam add-user-to-group --user-name alice --group-name cafe-developers
awslocal iam get-group --group-name cafe-developers
```

### Policies
```bash
awslocal iam create-policy --policy-name LeCafe-Developer-S3 --policy-document file://policy.json
awslocal iam attach-group-policy --group-name cafe-developers --policy-arn ARN
awslocal iam list-attached-group-policies --group-name cafe-developers
```

### Roles
```bash
awslocal iam create-role --role-name LeCafe-App-Role --assume-role-policy-document file://trust.json
awslocal iam put-role-policy --role-name LeCafe-App-Role --policy-name Permissions --policy-document file://permissions.json
awslocal iam get-role --role-name LeCafe-App-Role
awslocal iam get-role-policy --role-name LeCafe-App-Role --policy-name LeCafe-App-Permissions
```

### STS (Role Assumption)
```bash
awslocal sts assume-role --role-arn arn:aws:iam::000000000000:role/LeCafe-App-Role --role-session-name LeCafeAppSession
awslocal sts get-caller-identity
```

## Concepts IAM Maîtrisés

### 1. Structure Hiérarchique
- **Users**: Entités humaines
- **Groups**: Collections d'utilisateurs avec permissions similaires
- **Policies**: Documents JSON définissant les permissions
- **Roles**: Entités temporaires pour applications

### 2. Principe du Moindre Privilège
- Permissions spécifiques seulement
- Resources ciblées (pas de *)
- Actions limitées au besoin

### 3. Policy JSON Syntaxe
- Version: toujours "2012-10-17"
- Statement: tableau de permissions
- Effect: Allow/Deny (Deny prioritaire)
- Action: opérations API spécifiques
- Resource: ARNs exacts des ressources

### 4. Service Roles vs Users
- **Users**: Credentials longs, accès humain
- **Roles**: Credentials temporaires, accès applicatif
- **Trust Policies**: Qui peut assumer le rôle

### 5. ARNs (Amazon Resource Names)
- Format: arn:aws:service:region:account:resource
- Identification unique de chaque ressource AWS
- Essentiel pour les politiques IAM

## Bonnes Pratiques Démontrées

### 1. Scalabilité
- Ajouter un développeur = ajouter au groupe cafe-developers
- Changer les permissions = modifier la politique du groupe
- Pas de gestion par utilisateur individuelle

### 2. Sécurité
- Moindre privilège appliqué
- Credentials temporaires pour applications
- Pas de permissions globales (*)

### 3. Maintenabilité
- Politiques réutilisables
- Structure claire et documentée
- Facile à auditer et déboguer

### 4. Audit Trail
- Toutes les actions tracées à l'identité
- Rôle assumé = actions tracées au rôle
- Facile d'identifier qui a fait quoi

## Le Café - Scénario Réel

### Équipe de Développement
- **Alice & Bob**: Développeurs avec accès S3 pour les assets
- **Charlie**: Operations avec monitoring EC2 read-only
- **Application**: Service role avec S3 + SQS pour le traitement

### Workflow de Permissions
1. **Nouveau développeur** -> Ajouter à cafe-developers
2. **Nouveau besoin** -> Modifier politique du groupe
3. **Nouvelle application** -> Créer nouveau rôle service

## Résultats Business

### 1. Productivité
- Développeurs peuvent travailler immédiatement
- Pas d'attente pour les permissions
- Workflow onboarding standardisé

### 2. Sécurité
- Chaque rôle a seulement les permissions nécessaires
- Pas de risque de permissions excessives
- Audit trail complet

### 3. Scalabilité
- Facile d'ajouter de nouveaux membres
- Structure évolutive avec l'entreprise
- Coût de maintenance minimal

### 4. Conformité
- Moindre privilège = compliance automatique
- Documentation intégrée dans les politiques
- Facile à auditer

## Prochaines Étapes

1. **Lab 02**: S3 avancé (versioning, lifecycle, static website)
2. **Lab 03**: EC2 (instances, security groups, key pairs)
3. **Lab 04**: SQS & SNS (messagerie avancée)
4. **Lab 05**: CloudFormation (Infrastructure as Code)

## Félicitations!

Vous avez maîtrisé:
- **Architecture IAM complète** pour une entreprise
- **Politiques personnalisées** JSON
- **Rôles service** et assumption
- **Best practices** de sécurité
- **Scalabilité** et maintenabilité

**Le Café a maintenant une infrastructure IAM de niveau production!** 

### Prêt pour Lab 02 - S3 avancé?
