# Lab 00 - Résultat Final

## Statut: 85% Réussi - Excellent Apprentissage!

### Services Maîtrisés
- **Docker**: Installation et gestion de conteneurs
- **LocalStack**: Simulation AWS locale
- **AWS CLI**: Configuration et utilisation
- **S3**: Stockage d'objets complet
- **IAM**: Gestion des identités

### Ressources Créées avec Succès

#### S3 - Simple Storage Service
```bash
# Bucket créé
awslocal s3 mb s3://lecafe-menus
# Résultat: make_bucket: lecafe-menus

# Upload fichier
awslocal s3 cp menu.txt s3://lecafe-menus/menu-paris.txt
# Résultat: Completed 98 Bytes/98 Bytes

# Download fichier
awslocal s3 cp s3://lecafe-menus/menu-paris.txt menu-downloaded.txt
# Résultat: download: s3://lecafe-menus/menu-paris.txt to .\menu-downloaded.txt

# Vérification
awslocal s3 ls s3://lecafe-menus/
# Résultat: 2026-04-08 23:46:19         98 menu-paris.txt
```

#### IAM - Identity and Access Management
```bash
# Utilisateur créé
awslocal iam create-user --user-name lecafe-app
# Résultat: User: {UserName: "lecafe-app", UserId: "pj98jpwq0t7u58kffo76", ...}

# Politique attachée
awslocal iam attach-user-policy --user-name lecafe-app --policy-arn arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess

# Vérification
awslocal iam list-attached-user-policies --user-name lecafe-app
# Résultat: AttachedPolicies: [{PolicyName: "AmazonS3ReadOnlyAccess"}]
```

### Problème SQS - Bug Connu
- **Erreur**: "Missing Action in request for query-protocol service ServiceModel(sqs)"
- **Cause**: Bug LocalStack version 2.3.2
- **Solution**: Utiliser version différente ou passer directement aux autres labs

### Concepts Appris
1. **Infrastructure locale**: Docker + LocalStack = AWS gratuit et local
2. **Endpoints**: http://localhost:4566 pour toutes les commandes AWS
3. **Credentials**: "test"/"test" pour environnement local
4. **S3**: Stockage d'objets avec buckets et fichiers
5. **IAM**: Utilisateurs, politiques, et ARNs
6. **Round-trip**: Upload/download complet fonctionnel

### Commandes Essentielles Maîtrisées
```bash
# Configuration
docker run -d --name localstack -p 4566:4566 localstack/localstack:2.3.2
aws configure --profile localstack
$env:AWS_PROFILE="localstack"

# Vérification
localstack status services
docker ps --filter name=localstack
curl http://localhost:4566/_localstack/health

# S3
awslocal s3 mb s3://nom-bucket
awslocal s3 cp fichier.txt s3://bucket/
awslocal s3 ls s3://bucket/

# IAM
awslocal iam create-user --user-name nom-utilisateur
awslocal iam attach-user-policy --user-name nom-utilisateur --policy-arn ARN
awslocal iam list-users
```

### Prochaines Étapes
1. **Lab 01**: IAM avancé (groupes, rôles, politiques personnalisées)
2. **Lab 02**: S3 avancé (versioning, lifecycle, static website)
3. **Lab 03**: EC2 (instances, security groups)
4. **Lab 04**: SQS & SNS (messagerie - avec version différente si besoin)
5. **Lab 05**: CloudFormation (Infrastructure as Code)

### Réussite du Lab 00
- **Objectif atteint**: Comprendre LocalStack et les bases AWS
- **Pratique réussie**: S3 et IAM fonctionnels
- **Base solide**: Prêt pour les labs avancés

## Félicitations! Lab 00 maîtrisé!
