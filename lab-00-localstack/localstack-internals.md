# LocalStack Internals - Lab 00

## Endpoints Disponibles

### Health Endpoint
```bash
curl http://localhost:4566/_localstack/health
```
**Résultat**: Tous les services disponibles (S3, IAM, SQS: running)

### Endpoints Non Disponibles (404)
- `/ _localstack/dashboard` - Dashboard UI
- `/ _localstack/swagger` - API Documentation  
- `/ _localstack/resources` - Resource Listing
- `/ _localstack/logs` - Logs Viewer

## Docker Logs Analysis

### Services Actifs
```
"services": {
    "s3": "available",
    "iam": "available", 
    "sqs": "running",
    ...
}
```

### Message SQS Traçabilité
```
2026-04-08T21:55:13.830 DEBUG --- [asgi_gw_2] l.services.sqs.models: de-queued message SqsMessage(id=348c06de-3200-4cc1-92cb-5e88f03c0b18) from arn:aws:sqs:us-east-1:000000000000:lecafe-orders
2026-04-08T21:55:13.831  INFO --- [asgi_gw_2] localstack.request.aws: AWS sqs.ReceiveMessage => 200
2026-04-08T21:55:44.077 DEBUG --- [functhread25] l.services.sqs.models: re-queueing inflight messages SqsMessage(id=348c06de-3200-4cc1-92cb-5e88f03c0b18,group=None) into queue arn:aws:sqs:us-east-1:000000000000:lecafe-orders
```

### Request HTTP Logging
```
2026-04-08T21:55:32.564 INFO --- [asgi_gw_2] localstack.request.http: GET /_localstack/dashboard => 404
2026-04-08T21:55:53.158 INFO --- [asgi_gw_2] localstack.request.http: GET /_localstack/swagger => 404
```

## Architecture Interne Observée

### 1. Plugin System
```
plugin.manager: instantiating plugin PluginSpec(localstack.aws.provider.cloudwatch:default)
```

### 2. Service Handlers
- `asgi_gw_1`, `asgi_gw_2` - Gateway workers
- `functhread25` - Background processing

### 3. Message Flow
1. **SendMessage**: Message créé avec ID unique
2. **ReceiveMessage**: Message dé-queué (dé-queued)
3. **Re-queueing**: Message remis en queue si non traité

### 4. Request Processing
- **AWS API**: `localstack.request.aws` (ex: SQS ReceiveMessage => 200)
- **HTTP API**: `localstack.request.http` (ex: Dashboard => 404)

## Conteneur Inspection

### Docker Commands Utiles
```bash
# Logs en temps réel
docker logs -f localstack

# Dernières lignes
docker logs localstack --tail 10

# Statut du conteneur
docker ps --filter name=localstack

# Inspection complète
docker inspect localstack
```

### Ports et Réseaux
- **4566**: Principal AWS API endpoint
- **4571**: Endpoint secondaire
- **Network**: Bridge Docker réseau

## Performance Observations

### Response Times
- **S3**: Upload/download instantané (< 1s)
- **IAM**: Création utilisateur instantanée
- **SQS**: Message processing < 1s

### Memory Usage
- Conteneur léger (~100-200MB)
- Services démarrés à la demande
- Messages stockés en mémoire

## Sécurité

### Authentication
- Credentials "test"/"test" acceptés
- Pas de validation réelle
- Environnement isolé

### Network Isolation
- Ports mappés localement
- Pas d'exposition externe
- Docker isolation

## Conclusion

LocalStack fournit une excellente simulation AWS locale avec:
- **Traçabilité complète**: Tous les appels loggués
- **Debugging facile**: Logs détaillés disponibles  
- **Performance**: Réponses rapides
- **Isolation**: Environnement sécurisé

**Limites de la version 2.3.2:**
- Dashboard UI non disponible
- Swagger API documentation manquante
- Certains endpoints internes limités

**Idéal pour:**
- Développement local
- Tests automatisés
- Apprentissage AWS
- Prototypage rapide
