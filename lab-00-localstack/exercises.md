# Lab 00 - Exercises

## Step 8 - Create an S3 Bucket (Le Café Menu Storage)

### Commands:
```bash
# Create the bucket
awslocal s3 mb s3://lecafe-menus

# Verify it exists
awslocal s3 ls

# Upload a sample menu file
echo "Espresso: 2.50 | Latte: 3.50 | Croissant: 2.00" > menu.txt
awslocal s3 cp menu.txt s3://lecafe-menus/menu-paris.txt

# Confirm the upload
awslocal s3 ls s3://lecafe-menus/

# Download it back to verify round-trip
awslocal s3 cp s3://lecafe-menus/menu-paris.txt menu-downloaded.txt
cat menu-downloaded.txt
```

### Key Concepts:
- `s3 mb` = CreateBucket API call
- `s3 ls` = ListBuckets API call
- Les fichiers sont stockés dans la mémoire de LocalStack

## Step 9 - Create an IAM User (Le Café App User)

### Commands:
```bash
# Create the IAM user
awslocal iam create-user --user-name lecafe-app

# List users to confirm
awslocal iam list-users

# Attach a policy - allow this user to read from S3
awslocal iam attach-user-policy \
  --user-name lecafe-app \
  --policy-arn arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess

# Verify the attached policies
awslocal iam list-attached-user-policies --user-name lecafe-app
```

### Key Concepts:
- IAM est le fondement de la sécurité AWS
- Pratiquer le principe du moindre privilège
- Même en environnement local, il faut suivre les bonnes pratiques

## Step 10 - Create an SQS Queue (Order Processing)

### Commands:
```bash
# Create a standard queue
awslocal sqs create-queue --queue-name lecafe-orders

# Get the queue URL
awslocal sqs get-queue-url --queue-name lecafe-orders

# Send a test order message
awslocal sqs send-message \
  --queue-url http://localhost:4566/000000000000/lecafe-orders \
  --message-body '{"item": "Latte", "size": "large", "table": 7}'

# Read the message back (simulating the kitchen consumer)
awslocal sqs receive-message \
  --queue-url http://localhost:4566/000000000000/lecafe-orders
```

### Key Concepts:
- SQS permet de découpler les producteurs des consommateurs
- Les messages incluent un ReceiptHandle pour la suppression après traitement
- Simulation du traitement asynchrone des commandes

## Notes importantes:
- Toutes ces commandes font de vrais appels API AWS, mais vers LocalStack au lieu du vrai AWS
- LocalStack stocke tout en mémoire dans le conteneur Docker
- C'est exactement le même comportement que le vrai AWS, mais localement et gratuitement
