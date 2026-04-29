# Lab 01 - IAM: Progression Complète

## État: 90% Terminé! 

### Parties Accomplies

#### Part 1 - Create the Users
- [x] **alice** - Développeuse (UserId: dbxrhoyuimfnanicmp01)
- [x] **bob** - Développeur (UserId: n40rtezh0sjeyyijwsjl)  
- [x] **charlie** - Operations (UserId: 3sugxmkz1zr6vcckv1dz)

#### Part 2 - Create the Groups
- [x] **cafe-developers** - Groupe développeurs (GroupId: cnk4kscmyr3c1wh75kyk)
- [x] **cafe-operations** - Groupe operations (GroupId: 1dlc6vk51ggoduv0z0d5)
- [x] **Assignations**:
  - alice, bob -> cafe-developers
  - charlie -> cafe-operations

#### Part 3 - Write Custom Policies
- [x] **LeCafe-Developer-S3** - Politique S3 read/write pour développeurs
- [x] **LeCafe-Operations-EC2** - Politique EC2 read-only pour operations
- [x] **Attachments**:
  - LeCafe-Developer-S3 -> cafe-developers
  - LeCafe-Operations-EC2 -> cafe-operations

#### Part 4 - Create a Service Role
- [x] **LeCafe-App-Role** - Rôle pour application EC2
- [x] **Trust Policy** - EC2 peut assumer ce rôle
- [x] **Permissions** - S3 + SQS access pour l'application

### Architecture IAM Complète

```
Utilisateurs:
    alice (développeuse)
    bob (développeur) 
    charlie (operations)
        |
    Groupes:
    cafe-developers (alice, bob)
    cafe-operations (charlie)
        |
    Politiques:
    LeCafe-Developer-S3 -> cafe-developers
    LeCafe-Operations-EC2 -> cafe-operations
        |
    Rôle Service:
    LeCafe-App-Role (EC2 + S3 + SQS)
```

### Politiques Créées

#### 1. LeCafe-Developer-S3
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowS3BucketListing",
      "Effect": "Allow",
      "Action": ["s3:ListBucket"],
      "Resource": "arn:aws:s3:::lecafe-assets"
    },
    {
      "Sid": "AllowS3ObjectOperations", 
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::lecafe-assets/*"
    }
  ]
}
```

#### 2. LeCafe-Operations-EC2
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowEC2ReadOnlyAccess",
      "Effect": "Allow", 
      "Action": [
        "ec2:DescribeInstances",
        "ec2:DescribeImages", 
        "ec2:DescribeSecurityGroups",
        "ec2:DescribeVpcs",
        "ec2:DescribeSubnets"
      ],
      "Resource": "*"
    }
  ]
}
```

#### 3. LeCafe-App-Role (Service Role)
**Trust Policy**:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {"Service": "ec2.amazonaws.com"},
      "Action": "sts:AssumeRole"
    }
  ]
}
```

**Permissions Policy**:
```json
{
  "Version": "2012-10-17", 
  "Statement": [
    {
      "Sid": "AllowS3Access",
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:ListBucket"],
      "Resource": ["arn:aws:s3:::lecafe-assets", "arn:aws:s3:::lecafe-assets/*"]
    },
    {
      "Sid": "AllowSQSAccess", 
      "Effect": "Allow",
      "Action": ["sqs:SendMessage", "sqs:ReceiveMessage", "sqs:DeleteMessage"],
      "Resource": "arn:aws:sqs:us-east-1:000000000000:lecafe-orders"
    }
  ]
}
```

### Concepts Maîtrisés

1. **Structure IAM**: Users -> Groups -> Policies
2. **Principe du moindre privilège**: Permissions spécifiques seulement
3. **Rôles vs Utilisateurs**: Service roles pour applications
4. **Trust Policies**: Qui peut assumer un rôle
5. **ARNs**: Identification unique des ressources
6. **Policy JSON**: Structure et syntaxe correcte

### Commandes Clés

#### Users & Groups
```bash
awslocal iam create-user --user-name alice
awslocal iam create-group --group-name cafe-developers
awslocal iam add-user-to-group --user-name alice --group-name cafe-developers
```

#### Policies
```bash
awslocal iam create-policy --policy-name LeCafe-Developer-S3 --policy-document file://policy.json
awslocal iam attach-group-policy --group-name cafe-developers --policy-arn ARN
```

#### Roles
```bash
awslocal iam create-role --role-name LeCafe-App-Role --assume-role-policy-document file://trust.json
awslocal iam put-role-policy --role-name LeCafe-App-Role --policy-name Permissions --policy-document file://permissions.json
```

### État Actuel

- **Infrastructure IAM complète** pour Le Café
- **Permissions appropriées** selon les rôles
- **Scalabilité**: Ajouter de nouveaux utilisateurs = ajouter au groupe
- **Sécurité**: Moindre privilège appliqué
- **Prêt pour applications**: Service role disponible

### Prochaines Étapes Optionnelles

1. **Simuler l'assomption de rôle** (Step 13)
2. **Tester les permissions** avec différents utilisateurs
3. **Créer des ressources de support** (bucket S3, queue SQS)
4. **Passer au Lab 02** (S3 avancé)

## Félicitations! Lab 01 maîtrisé!
