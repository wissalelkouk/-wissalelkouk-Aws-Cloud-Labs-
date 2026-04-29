# Lab 02 - S3: Object Storage and Lifecycle Management

## Overview
Ce laboratoire vous apprend à utiliser S3 pour stocker des objets et gérer leur cycle de vie.

## Learning Objectives
- Expliquer comment S3 organise les données et pourquoi ce n'est pas un système de fichiers traditionnel
- Créer et configurer des buckets S3 avec versioning activé
- Uploader, récupérer et supprimer des objets via CLI et API S3
- Écrire une bucket policy pour contrôler l'accès au niveau ressource
- Configurer une règle de lifecycle pour transitionner ou expirer automatiquement des objets
- Héberger un site web statique directement depuis un bucket S3
- Reconnaître les configurations de sécurité S3 les plus courantes

## Prerequisites
- Labs 00 et 01 complétés
- LocalStack en cours d'exécution
- awslocal configuré

## Scenario - Le Café's Digital Presence
Le Café étend sa présence numérique et a besoin de stocker des assets, des logs et héberger un site web.

## Key Concept - S3 Is Not a File System
- S3 est un stockage d'objets, pas un système de fichiers hiérarchique
- Pas de dossiers réels, juste des préfixes dans les clés d'objets
- Chaque objet a une clé unique et des métadonnées
- Le versioning permet de conserver plusieurs versions d'un objet

## Structure des Buckets
1. **lecafe-assets** - Images, logos, fichiers CSS (avec versioning)
2. **lecafe-logs** - Logs d'application (avec lifecycle rules)
3. **lecafe-website** - Site web statique (accès public)

## Prochaines Étapes
Configuration des buckets, manipulation d'objets, politiques de sécurité et hébergement web.
