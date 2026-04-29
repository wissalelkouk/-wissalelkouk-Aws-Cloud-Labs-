# Structure JSON des Politiques IAM - Explication Détaillée

## Structure de Base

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

## Explication de Chaque Champ

### 1. Version
```json
"Version": "2012-10-17"
```
- **Toujours "2012-10-17"** - C'est la version du langage de politique
- **Pas une date à changer** - Ne la modifiez jamais
- **Obligatoire** - Sans ce champ, la politique est invalide

### 2. Statement
```json
"Statement": [...]
```
- **Tableau de permissions** - Une politique peut contenir plusieurs blocs
- **Ordre d'évaluation** - AWS évalue chaque statement dans l'ordre
- **Logique cumulative** - Tous les statements s'appliquent ensemble

### 3. Sid (Statement ID)
```json
"Sid": "AllowS3BucketListing"
```
- **Optionnel** - Label pour votre documentation
- **Unique dans la politique** - Deux statements ne peuvent avoir le même Sid
- **Aide au débogage** - Facilite l'identification des permissions

### 4. Effect
```json
"Effect": "Allow"
```
- **"Allow"** - Accorde explicitement la permission
- **"Deny"** - Refuse explicitement la permission
- **Important**: **Deny l'emporte toujours sur Allow** - C'est la règle d'or d'IAM

### 5. Action
```json
"Action": ["s3:ListBucket", "s3:GetObject"]
```
- **Liste d'opérations API** - Actions spécifiques permises
- **Format**: `service:ActionName`
- **Wildcards possibles**: `"s3:*"` = toutes les actions S3

### 6. Resource
```json
"Resource": "arn:aws:s3:::lecafe-assets/*"
```
- **ARN (Amazon Resource Name)** - Identifiant unique de la ressource
- **Format**: `arn:aws:service:region:account:resource`
- **Wildcards**: `*` = n'importe quelle ressource

## ARN Expliqué en Détail

```
arn:aws:s3:::lecafe-assets/*
```

Décomposition:
- `arn` - Prefix standard
- `aws` - Fournisseur de cloud
- `s3` - Service AWS
- `region` - Vide pour S3 (global)
- `account` - 000000000000 (compte LocalStack)
- `resource` - lecafe-assets/* (tous les objets dans le bucket)

## Différence Critique: Bucket vs Objets

### S3 Bucket (conteneur)
```json
"Resource": "arn:aws:s3:::lecafe-assets"
"Action": ["s3:ListBucket"]
```
- S'applique AU bucket lui-même
- Pour lister, supprimer le bucket

### S3 Objects (contenu)
```json
"Resource": "arn:aws:s3:::lecafe-assets/*"
"Action": ["s3:GetObject", "s3:PutObject"]
```
- S'applique AUX objets DANS le bucket
- Le `/*` signifie "tous les objets dans ce bucket"

## Pourquoi Deux Statements Séparés?

**Erreur classique**: Mettre `s3:GetObject` sur l'ARN du bucket

```json
# INCORRECT - Ne fonctionnera pas!
{
  "Action": ["s3:GetObject"],
  "Resource": "arn:aws:s3:::lecafe-assets"  # Bucket ARN
}
```

**Correct**:
```json
# CORRECT
{
  "Action": ["s3:ListBucket"],
  "Resource": "arn:aws:s3:::lecafe-assets"  # Bucket ARN
},
{
  "Action": ["s3:GetObject"],
  "Resource": "arn:aws:s3:::lecafe-assets/*"  # Objects ARN
}
```

## Bonnes Pratiques

### 1. Principe du Moindre Privilège
```json
{
  "Action": ["s3:GetObject"],  # Spécifique
  // PAS "Action": ["s3:*"]     # Trop large
}
```

### 2. Resources Spécifiques
```json
"Resource": "arn:aws:s3:::lecafe-assets/*"  # Spécifique
// PAS "Resource": "*"                     # Trop dangereux
```

### 3. SIDs Descriptifs
```json
"Sid": "AllowS3ReadAccessToAssetsBucket"  # Clair
// PAS "Sid": "Policy1"                    # Confus
```

## Logique d'Évaluation AWS

1. **Default Deny** - Si aucune permission explicite = refusé
2. **Allow** - Si un statement Allow correspond = autorisé
3. **Deny** - Si un statement Deny correspond = refusé (prioritaire)
4. **Explicit > Implicit** - Les permissions explicites l'emportent

## Exemple Complet

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowBucketListing",
      "Effect": "Allow",
      "Action": ["s3:ListBucket"],
      "Resource": "arn:aws:s3:::lecafe-assets"
    },
    {
      "Sid": "AllowObjectOperations",
      "Effect": "Allow", 
      "Action": ["s3:GetObject", "s3:PutObject"],
      "Resource": "arn:aws:s3:::lecafe-assets/*"
    },
    {
      "Sid": "DenyProductionBuckets",
      "Effect": "Deny",
      "Action": ["s3:*"],
      "Resource": "arn:aws:s3:::production-*"
    }
  ]
}
```

Cette politique:
- Permet de lister le bucket lecafe-assets
- Permet de lire/écrire des objets dans le bucket
- **Interdit** tout accès aux buckets de production (prioritaire)

## Conclusion

Comprendre cette structure est essentiel car:
- **Une erreur = sécurité compromise**
- **Les politiques sont évaluées strictement**
- **Les erreurs sont difficiles à déboguer**
- **Les impacts peuvent être catastrophiques en production**

Prenez toujours le temps de vérifier chaque champ!
