# Part 5 - Simulate and Verify Permissions

## État Actuel
- **Rôle assumé**: LeCafe-App-Role/LeCafeAppSession
- **Identity**: arn:aws:sts::000000000000:assumed-role/LeCafe-App-Role/LeCafeAppSession
- **Credentials**: Temporaires (expirent à 23:10:10)

## Permissions à Tester

### 1. S3 Permissions (Doivent fonctionner)
Le rôle LeCafe-App-Role a:
- `s3:ListBucket` sur `arn:aws:s3:::lecafe-assets`
- `s3:GetObject`, `s3:PutObject`, `s3:DeleteObject` sur `arn:aws:s3:::lecafe-assets/*`

### 2. SQS Permissions (Doivent fonctionner)
Le rôle a:
- `sqs:SendMessage`, `sqs:ReceiveMessage`, `sqs:DeleteMessage` sur la queue lecafe-orders

### 3. EC2 Permissions (Doivent échouer)
Le rôle n'a PAS de permissions EC2 - devrait être refusé

## Tests à Exécuter

### Step 14 - Create Supporting Resources

```bash
# Créer le bucket S3 pour les tests
awslocal s3 mb s3://lecafe-assets

# Créer la queue SQS pour les tests
awslocal sqs create-queue --queue-name lecafe-orders
```

### Step 15 - Test S3 Permissions

```bash
# Test 1: Lister les buckets (devrait montrer lecafe-assets)
awslocal s3 ls

# Test 2: Lister le contenu du bucket (devrait être vide au début)
awslocal s3 ls s3://lecafe-assets/

# Test 3: Uploader un fichier (devrait fonctionner)
echo "test file content" > test.txt
awslocal s3 cp test.txt s3://lecafe-assets/test.txt

# Test 4: Download le fichier (devrait fonctionner)
awslocal s3 cp s3://lecafe-assets/test.txt downloaded.txt

# Test 5: Supprimer le fichier (devrait fonctionner)
awslocal s3 rm s3://lecafe-assets/test.txt
```

### Step 16 - Test SQS Permissions

```bash
# Test 1: Lister les queues (devrait montrer lecafe-orders)
awslocal sqs list-queues

# Test 2: Envoyer un message (devrait fonctionner)
awslocal sqs send-message --queue-url http://localhost:4566/000000000000/lecafe-orders --message-body '{"test": "message from role"}'

# Test 3: Recevoir un message (devrait fonctionner)
awslocal sqs receive-message --queue-url http://localhost:4566/000000000000/lecafe-orders
```

### Step 17 - Test EC2 Permissions (Devrait échouer)

```bash
# Test: Lister les instances EC2 (devrait être refusé)
awslocal ec2 describe-instances

# Test: Lister les images AMI (devrait être refusé)
awslocal ec2 describe-images
```

### Step 18 - Test IAM Permissions (Devrait échouer)

```bash
# Test: Lister les utilisateurs (devrait être refusé)
awslocal iam list-users

# Test: Lister les rôles (devrait être refusé)
awslocal iam list-roles
```

## Résultats Attendus

### Succès Attendus
- S3: Toutes les opérations sur lecafe-assets fonctionnent
- SQS: Send/Receive/Delete messages fonctionnent
- STS: get-caller-identity montre le rôle assumé

### Échecs Attendus (AccessDenied)
- EC2: describe-instances refusé
- IAM: list-users refusé
- Autres services: Refusés par défaut

## Pourquoi ces Tests Sont Importants

### 1. Validation du Moindre Privilège
- Confirme que le rôle n'a QUE les permissions nécessaires
- Vérifie qu'il ne peut pas accéder à d'autres services

### 2. Simulation Réelle
- Reproduit exactement comment une application utiliserait le rôle
- Démontre le workflow de credentials temporaires

### 3. Débogage de Politiques
- Identifie les erreurs dans les politiques IAM
- Confirme que les ARNs sont corrects

### 4. Security Validation
- Prouve que les permissions sont correctement scoped
- Montre l'efficacité des politiques deny

## Commandes Complètes

```bash
# Créer les ressources de test
awslocal s3 mb s3://lecafe-assets
awslocal sqs create-queue --queue-name lecafe-orders

# Tests S3
awslocal s3 ls
awslocal s3 ls s3://lecafe-assets/
echo "test" > test.txt
awslocal s3 cp test.txt s3://lecafe-assets/test.txt
awslocal s3 cp s3://lecafe-assets/test.txt downloaded.txt
awslocal s3 rm s3://lecafe-assets/test.txt

# Tests SQS
awslocal sqs list-queues
awslocal sqs send-message --queue-url http://localhost:4566/000000000000/lecafe-orders --message-body '{"test": "message"}'
awslocal sqs receive-message --queue-url http://localhost:4566/000000000000/lecafe-orders

# Tests négatifs
awslocal ec2 describe-instances  # Doit échouer
awslocal iam list-users          # Doit échouer
```

## Conclusion

Ces tests valident que:
1. **Le rôle fonctionne** avec les permissions prévues
2. **Le moindre privilège** est correctement appliqué
3. **Les credentials temporaires** fonctionnent comme attendu
4. **L'architecture IAM** est sécurisée et fonctionnelle

C'est exactement comment les applications AWS utilisent les rôles en production!
