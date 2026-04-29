# Step 13 - Simulate Assuming the Role

## Concept

Dans AWS réel, une instance EC2 avec un profil d'instance obtient automatiquement des credentials temporaires pour assumer le rôle attaché. Avec LocalStack, nous simulons ce processus manuellement.

## Processus de Simulation

### 1. Obtenir des Credentials Temporaires

```bash
# Simuler l'assomption du rôle
awslocal sts assume-role --role-arn arn:aws:iam::000000000000:role/LeCafe-App-Role --role-session-name LeCafeAppSession
```

### 2. Extraire et Utiliser les Credentials

La réponse contiendra:
- **AccessKeyId**: Clé d'accès temporaire
- **SecretAccessKey**: Clé secrète temporaire  
- **SessionToken**: Token de session
- **Expiration**: Durée de validité (généralement 1 heure)

### 3. Configurer l'Environnement avec les Temp Credentials

```bash
export AWS_ACCESS_KEY_ID=<temp_access_key>
export AWS_SECRET_ACCESS_KEY=<temp_secret_key>
export AWS_SESSION_TOKEN=<session_token>
```

### 4. Tester les Permissions du Rôle

```bash
# Tester l'accès S3 (devrait fonctionner)
awslocal s3 ls s3://lecafe-assets

# Tester l'accès SQS (devrait fonctionner)  
awslocal sqs receive-message --queue-url http://localhost:4566/000000000000/lecafe-orders

# Tester l'accès non-autorisé (devrait échouer)
awslocal ec2 describe-instances  # Pas dans les permissions du rôle
```

## Pourquoi cette Simulation est Importante

### 1. Comprendre les Credentials Temporaires
- **Durée de vie limitée**: Sécurité automatique
- **Rotation automatique**: Pas besoin de gérer manuellement
- **Scope limité**: Permissions seulement du rôle assumé

### 2. Validation des Permissions
- **Vérification pratique**: Confirme que les politiques fonctionnent
- **Debugging**: Identifie les permissions manquantes
- **Testing**: Simule le comportement réel de l'application

### 3. Security Best Practices
- **Moindre privilège**: L'application n'a que les permissions nécessaires
- **Pas de credentials longs**: Réduit le risque de compromission
- **Audit trail**: Toutes les actions sont tracées au rôle assumé

## Workflow Réel vs Simulation

### Production (EC2 Instance Profile)
```
EC2 Instance -> IAM Instance Profile -> STS AssumeRole -> Temp Credentials -> AWS API Calls
```

### LocalStack (Manual Simulation)
```
Manual STS Call -> Extract Credentials -> Set Environment Variables -> AWS CLI Calls
```

## Résultats Attendus

### Succès Attendus
- S3: List/read/write sur lecafe-assets
- SQS: Send/receive/delete messages
- STS: GetCallerIdentity montrera le rôle assumé

### Échecs Attendus  
- EC2: Pas de permissions describe-instances
- IAM: Pas de permissions list-users
- Autres services: Refusés par défaut

## Commandes Complètes

```bash
# Step 1: Assumer le rôle
awslocal sts assume-role --role-arn arn:aws:iam::000000000000:role/LeCafe-App-Role --role-session-name LeCafeAppSession

# Step 2: Extraire les credentials (manuellement depuis la réponse)
# Step 3: Configurer l'environnement
export AWS_ACCESS_KEY_ID=<FROM_RESPONSE>
export AWS_SECRET_ACCESS_KEY=<FROM_RESPONSE>  
export AWS_SESSION_TOKEN=<FROM_RESPONSE>

# Step 4: Tester les permissions
awslocal s3 ls
awslocal sqs list-queues
awslocal sts get-caller-identity
```

Cette simulation démontre comment les applications AWS utilisent réellement les rôles IAM en production!
