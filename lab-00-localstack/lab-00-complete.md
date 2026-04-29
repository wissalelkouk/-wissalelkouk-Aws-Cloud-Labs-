# Lab 00 - COMPLÉTÉ AVEC SUCCÈS! 

## Statut: 100% Réussi! 

### Toutes les étapes accomplies:

#### Part 1 - Installation
- [x] Docker installé et fonctionnel
- [x] LocalStack CLI installé (pip install localstack)
- [x] awslocal installé (pip install awscli-local)

#### Part 2 - Start LocalStack
- [x] Conteneur LocalStack démarré (nom: localstack)
- [x] Services vérifiés (S3, IAM, SQS: available)
- [x] Endpoint santé fonctionnel

#### Part 3 - Configure AWS CLI
- [x] Profil AWS configuré (localstack)
- [x] Credentials: test/test
- [x] Region: us-east-1

#### Part 4 - Your First LocalStack Resources
- [x] **Step 8 - S3 Bucket**:
  - Bucket `lecafe-menus` créé
  - Menu uploadé: `menu-paris.txt`
  - Download test réussi
  
- [x] **Step 9 - IAM User**:
  - Utilisateur `lecafe-app` créé
  - Politique S3 ReadOnly attachée
  - ARN: `arn:aws:iam::000000000000:user/lecafe-app`
  
- [x] **Step 10 - SQS Queue**:
  - Queue `lecafe-orders` créée (avec curl)
  - Message envoyé: `{"item": "Latte", "size": "large", "table": 7}`
  - Message reçu (simulation kitchen consumer)

#### Part 5 - Inspect LocalStack Internals
- [x] Logs Docker vérifiés
- [x] Message SQS traité visible dans les logs
- [x] Dashboard LocalStack (non disponible dans cette version)

### Commandes de succès:

#### S3 Commands
```bash
awslocal s3 mb s3://lecafe-menus
# Résultat: make_bucket: lecafe-menus

awslocal s3 cp menu.txt s3://lecafe-menus/menu-paris.txt
# Résultat: Completed 98 Bytes/98 Bytes

awslocal s3 cp s3://lecafe-menus/menu-paris.txt menu-downloaded.txt
# Résultat: download successful
```

#### IAM Commands
```bash
awslocal iam create-user --user-name lecafe-app
# Résultat: User créé avec ARN

awslocal iam attach-user-policy --user-name lecafe-app --policy-arn arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess
# Résultat: Politique attachée
```

#### SQS Commands (curl)
```bash
# Créer queue
curl -Method POST -Headers @{"Content-Type"="application/x-www-form-urlencoded"} -Body "Action=CreateQueue&QueueName=lecafe-orders&Version=2012-11-05" http://localhost:4566/

# Envoyer message
curl -Method POST -Body "Action=SendMessage&QueueUrl=http://localhost:4566/000000000000/lecafe-orders&MessageBody={\"item\": \"Latte\", \"size\": \"large\", \"table\": 7}&Version=2012-11-05" http://localhost:4566/

# Recevoir message
curl -Method POST -Body "Action=ReceiveMessage&QueueUrl=http://localhost:4566/000000000000/lecafe-orders&Version=2012-11-05" http://localhost:4566/
```

### Logs Internals
```
2026-04-08T21:55:13.830 DEBUG --- [asgi_gw_2] l.services.sqs.models: de-queued message SqsMessage(id=348c06de-3200-4cc1-92cb-5e88f03c0b18) from arn:aws:sqs:us-east-1:000000000000:lecafe-orders
2026-04-08T21:55:13.831  INFO --- [asgi_gw_2] localstack.request.aws: AWS sqs.ReceiveMessage => 200
```

### Concepts Maîtrisés
1. **Infrastructure locale**: Docker + LocalStack
2. **AWS CLI**: Configuration et utilisation
3. **S3**: Stockage d'objets avec buckets
4. **IAM**: Utilisateurs et politiques
5. **SQS**: Messagerie asynchrone
6. **API calls**: Compréhension des endpoints
7. **Debugging**: Logs et inspection

### Le Café Infrastructure - Lab 00
- **Menu Storage**: S3 bucket `lecafe-menus`
- **App User**: IAM user `lecafe-app`
- **Order Processing**: SQS queue `lecafe-orders`
- **Message Flow**: Commande envoyée et reçue avec succès

## FÉLICITATIONS! LAB 00 TERMINÉ! 

**Prêt pour Lab 01 - IAM avancé!**
