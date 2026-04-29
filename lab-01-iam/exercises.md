# Lab 01 - Exercises

## Part 2 - Create the Groups

### Step 3 - Create the Two Staff Groups
```bash
awslocal iam create-group --group-name cafe-developers
awslocal iam create-group --group-name cafe-operations
```

### Step 4 - Add Users to Their Respective Groups
```bash
# Developers group
awslocal iam add-user-to-group --user-name alice --group-name cafe-developers
awslocal iam add-user-to-group --user-name bob --group-name cafe-developers

# Operations group
awslocal iam add-user-to-group --user-name charlie --group-name cafe-operations

# Confirm group membership
awslocal iam get-group --group-name cafe-developers
awslocal iam get-group --group-name cafe-operations
```

**Pourquoi c'est important ?** Si Le Café embauche 5 développeurs le mois prochain, il suffit de les ajouter au groupe `cafe-developers` et ils auront instantanément les permissions correctes.

## Part 3 - Write Custom Policies

### Step 5 - Understand the Policy JSON Structure
Structure d'une politique IAM:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "HumanReadableLabel",
      "Effect": "Allow",
      "Action": ["service:ActionName"],
      "Resource": "arn:aws:service:region:account:resource"
    }
  ]
}
```

**Explication des champs:**
- `Version`: Toujours "2012-10-17" (version du langage de politique)
- `Statement`: Tableau de blocs de permissions
- `Sid`: Label optionnel pour documentation
- `Effect`: "Allow" ou "Deny" (AWS par défaut refuse tout)
- `Action`: Opérations API spécifiques permises
- `Resource`: Scope des permissions (éviter "*" en production)

### Step 6 - Create the Developer Policy (S3 Read/Write)

Créer le fichier de politique:
```bash
cat > /tmp/developer-s3-policy.json << 'EOF'
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowS3BucketListing",
      "Effect": "Allow",
      "Action": [
        "s3:ListBucket"
      ],
      "Resource": "arn:aws:s3:::lecafe-assets"
    },
    {
      "Sid": "AllowS3ObjectOperations",
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject"
      ],
      "Resource": "arn:aws:s3:::lecafe-assets/*"
    }
  ]
}
EOF
```

**Note importante:** 
- `s3:ListBucket` s'applique au bucket ARN: `arn:aws:s3:::lecafe-assets`
- Les opérations sur objets s'appliquent aux objets: `arn:aws:s3:::lecafe-assets/*`
- Le `/*` à la fin signifie "n'importe quel objet dans ce bucket"

Enregistrer la politique:
```bash
awslocal iam create-policy \
  --policy-name LeCafe-Developer-S3 \
  --policy-document file:///tmp/developer-s3-policy.json
```

## Key Concepts
- **Principe du moindre privilège**: Donner seulement les permissions nécessaires
- **Gestion par groupe**: Plus scalable que la gestion par utilisateur
- **ARN spécifiques**: Éviter les ressources génériques avec "*"
- **Séparation des permissions**: Différents statements pour différents types de ressources
