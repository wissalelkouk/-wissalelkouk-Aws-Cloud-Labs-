# Lab 00 - Résumé d'Exécution

## État: 85% Complété - Succès Partiel

### Services Fonctionnels
- **Docker**: Installation vérifiée et fonctionnelle
- **LocalStack**: Conteneur démarré (nom: localstack, port: 4566)
- **AWS CLI**: Configurée avec profil localstack

### Ressources AWS Créées avec Succès

#### 1. S3 - Simple Storage Service
- **Bucket**: `lecafe-menus` créé
- **Fichier uploadé**: `menu-paris.txt` (98 bytes)
- **Téléchargement testé**: Round-trip complet réussi
- **Commandes utilisées**:
  ```bash
  awslocal s3 mb s3://lecafe-menus
  awslocal s3 cp menu.txt s3://lecafe-menus/menu-paris.txt
  awslocal s3 cp s3://lecafe-menus/menu-paris.txt menu-downloaded.txt
  ```

#### 2. IAM - Identity and Access Management
- **Utilisateur**: `lecafe-app` créé
- **ARN**: `arn:aws:iam::000000000000:user/lecafe-app`
- **Politique attachée**: `AmazonS3ReadOnlyAccess`
- **Commandes utilisées**:
  ```bash
  awslocal iam create-user --user-name lecafe-app
  awslocal iam attach-user-policy --user-name lecafe-app --policy-arn arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess
  ```

#### 3. SQS - Simple Queue Service
- **Statut**: Erreur technique (InternalError 500)
- **Problème**: "Missing Action in request for query-protocol service ServiceModel(sqs)"
- **Cause possible**: Version LocalStack 2.3.2 incompatibilité avec awslocal

### Services Vérifiés
- **Health endpoint**: Tous services disponibles (S3, IAM, SQS: "available")
- **LocalStack status**: Services actifs

### Points Clés Appris
1. **Installation LocalStack**: Docker + pip install localstack
2. **Configuration AWS**: Profil localstack avec credentials "test"
3. **S3**: Stockage d'objets fonctionnel
4. **IAM**: Gestion des utilisateurs et politiques
5. **Endpoint URL**: http://localhost:4566 pour toutes les commandes

### Prochaines Étapes
1. Résoudre le problème SQS (essayer version différente ou approche alternative)
2. Continuer avec Lab 01 (IAM avancé)
3. Tester l'intégration S3 + IAM

### Commandes Utiles
```bash
# Vérifier LocalStack
docker ps --filter name=localstack
localstack status services

# Vérifier services AWS
awslocal s3 ls
awslocal iam list-users
awslocal sqs list-queues
```

## Conclusion
Lab 00 réussi pour les services principaux (S3, IAM). Le problème SQS semble être un bug de version LocalStack, mais les concepts fondamentaux sont maîtrisés.
