# Step 15 - Inspect the Full IAM Picture

## Vue d'Ensemble Complète

### État Actuel du Système
- **Rôle assumé**: LeCafe-App-Role/LeCafeAppSession
- **Identity**: arn:aws:sts::000000000000:assumed-role/LeCafe-App-Role/LeCafeAppSession
- **Permissions actives**: Celles du rôle LeCafe-App-Role

## Architecture IAM Complète

```
Compte: 000000000000 (LocalStack)
|
+--- Utilisateurs (3)
|    +--- alice (dbxrhoyuimfnanicmp01)
|    |    +--- Membre: cafe-developers
|    |    +--- Permissions: LeCafe-Developer-S3 (via groupe)
|    |
|    +--- bob (n40rtezh0sjeyyijwsjl)
|    |    +--- Membre: cafe-developers  
|    |    +--- Permissions: LeCafe-Developer-S3 (via groupe)
|    |
|    +--- charlie (3sugxmkz1zr6vcckv1dz)
|         +--- Membre: cafe-operations
|         +--- Permissions: LeCafe-Operations-EC2 (via groupe)
|
+--- Groupes (2)
|    +--- cafe-developers (cnk4kscmyr3c1wh75kyk)
|    |    +--- Membres: alice, bob
|    |    +--- Politique: LeCafe-Developer-S3
|    |
|    +--- cafe-operations (1dlc6vk51ggoduv0z0d5)
|         +--- Membres: charlie
|         +--- Politique: LeCafe-Operations-EC2
|
+--- Politiques (2)
|    +--- LeCafe-Developer-S3 (A4EHBP5JP7FKKQKJDI4HP)
|    |    +--- Attachée: cafe-developers
|    |    +--- Permissions: S3 read/write sur lecafe-assets
|    |
|    +--- LeCafe-Operations-EC2 (AW9YBJBQYOLFQS6PVTSF5)
|         +--- Attachée: cafe-operations
|         +--- Permissions: EC2 read-only
|
+--- Rôles (1)
     +--- LeCafe-App-Role (AROAQAAAAAAAHYNWDK5SR)
          +--- Trust: EC2 peut assumer
          +--- Permissions: S3 + SQS access
```

## Commandes d'Inspection

### 1. Lister Tous les Utilisateurs
```bash
awslocal iam list-users
```

**Résultat attendu**:
```json
{
  "Users": [
    {"UserName": "alice", "UserId": "dbxrhoyuimfnanicmp01", "Arn": "arn:aws:iam::000000000000:user/alice"},
    {"UserName": "bob", "UserId": "n40rtezh0sjeyyijwsjl", "Arn": "arn:aws:iam::000000000000:user/bob"},
    {"UserName": "charlie", "UserId": "3sugxmkz1zr6vcckv1dz", "Arn": "arn:aws:iam::000000000000:user/charlie"}
  ]
}
```

### 2. Lister Tous les Groupes
```bash
awslocal iam list-groups
```

**Résultat attendu**:
```json
{
  "Groups": [
    {"GroupName": "cafe-developers", "GroupId": "cnk4kscmyr3c1wh75kyk"},
    {"GroupName": "cafe-operations", "GroupId": "1dlc6vk51ggoduv0z0d5"}
  ]
}
```

### 3. Lister Toutes les Politiques
```bash
awslocal iam list-policies --scope Local
```

**Résultat attendu**:
```json
{
  "Policies": [
    {"PolicyName": "LeCafe-Developer-S3", "Arn": "arn:aws:iam::000000000000:policy/LeCafe-Developer-S3"},
    {"PolicyName": "LeCafe-Operations-EC2", "Arn": "arn:aws:iam::000000000000:policy/LeCafe-Operations-EC2"}
  ]
}
```

### 4. Lister Tous les Rôles
```bash
awslocal iam list-roles
```

**Résultat attendu**:
```json
{
  "Roles": [
    {
      "RoleName": "LeCafe-App-Role",
      "RoleId": "AROAQAAAAAAAHYNWDK5SR",
      "Arn": "arn:aws:iam::000000000000:role/LeCafe-App-Role"
    }
  ]
}
```

### 5. Vérifier l'Identité Actuelle
```bash
awslocal sts get-caller-identity
```

**Résultat actuel**:
```json
{
  "UserId": "AROAQAAAAAAAHYNWDK5SR:LeCafeAppSession",
  "Account": "000000000000", 
  "Arn": "arn:aws:sts::000000000000:assumed-role/LeCafe-App-Role/LeCafeAppSession"
}
```

## Flux de Permissions

### Pour un Utilisateur (alice/bob)
```
alice/bob -> cafe-developers (groupe) -> LeCafe-Developer-S3 (politique) -> S3 permissions
```

### Pour un Utilisateur (charlie)
```
charlie -> cafe-operations (groupe) -> LeCafe-Operations-EC2 (politique) -> EC2 read-only
```

### Pour une Application (EC2)
```
EC2 Instance -> AssumeRole -> LeCafe-App-Role -> S3 + SQS permissions
```

## Validation des Permissions

### Alice/Bob peuvent:
- [x] Lister les buckets S3
- [x] Lire/écrire/supprimer des objets dans lecafe-assets
- [ ] Lister les instances EC2 (pas de permissions)

### Charlie peut:
- [ ] Accéder aux buckets S3 (pas de permissions)
- [x] Lister les instances EC2 (read-only)
- [x] Voir les images, security groups, VPCs

### LeCafe-App-Role peut:
- [x] Accéder S3 (lecafe-assets)
- [x] Envoyer/recevoir des messages SQS
- [ ] Lister les utilisateurs IAM (pas de permissions)

## Bonnes Pratiques Démontrées

### 1. Moindre Privilège
- Chaque groupe a seulement les permissions nécessaires
- Les développeurs n'ont pas accès EC2
- Les operations n'ont pas accès S3

### 2. Gestion par Groupe
- Scalable: ajouter un développeur = ajouter au groupe
- Maintenable: changer les permissions = modifier la politique du groupe
- Consistent: tous les membres du groupe ont les mêmes permissions

### 3. Séparation des Responsabilités
- Utilisateurs humains: accès via groupes
- Applications: accès via rôles
- Permissions spécifiques au cas d'usage

### 4. Audit Trail
- Toutes les actions sont tracées à l'identité
- Rôle assumé = actions tracées au rôle, pas à l'utilisateur
- Facile à identifier qui a fait quoi

## État de Sécurité

### Forces
- [x] Pas de permissions globales (*)
- [x] Resources spécifiques (lecafe-assets)
- [x] Actions spécifiques (pas de * actions)
- [x] Séparation claire des rôles
- [x] Credentials temporaires pour applications

### Améliorations Possibles
- [ ] Ajouter des politiques Deny explicites
- [ ] Implémenter MFA pour les utilisateurs
- [ ] Ajouter des tags pour le tracking
- [ ] Utiliser des conditions plus restrictives

## Conclusion

Cette architecture IAM démontre:
- **Sécurité**: Moindre privilège appliqué
- **Scalabilité**: Gestion par groupe
- **Maintenabilité**: Politiques réutilisables
- **Auditabilité**: Traçabilité complète
- **Flexibilité**: Facile à étendre

C'est exactement comme une entreprise organiserait ses permissions AWS en production!
