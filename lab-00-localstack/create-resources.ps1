# Script pour créer les ressources AWS Le Café - Lab 00
$endpoint = "http://localhost:4566"

Write-Host "=== Création des ressources AWS pour Le Café ==="
Write-Host "Endpoint: $endpoint"
Write-Host ""

# Step 8 - Create S3 Bucket
Write-Host "Step 8 - Création du bucket S3 lecafe-menus:"
try {
    $result = aws --endpoint-url $endpoint s3 mb s3://lecafe-menus
    Write-Host "Bucket créé: $result"
} catch {
    Write-Host "Erreur: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "Vérification du bucket:"
try {
    $result = aws --endpoint-url $endpoint s3 ls
    Write-Host "Buckets: $result"
} catch {
    Write-Host "Erreur: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "Upload d'un menu exemple:"
$menuContent = "Espresso: 2.50 | Latte: 3.50 | Croissant: 2.00"
$menuContent | Out-File -FilePath "menu.txt" -Encoding UTF8

try {
    $result = aws --endpoint-url $endpoint s3 cp menu.txt s3://lecafe-menus/menu-paris.txt
    Write-Host "Menu uploadé: $result"
} catch {
    Write-Host "Erreur: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "Vérification du contenu du bucket:"
try {
    $result = aws --endpoint-url $endpoint s3 ls s3://lecafe-menus/
    Write-Host "Contenu: $result"
} catch {
    Write-Host "Erreur: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "=== Step 9 - Création utilisateur IAM ==="
Write-Host "Création de l'utilisateur lecafe-app:"
try {
    $result = aws --endpoint-url $endpoint iam create-user --user-name lecafe-app
    Write-Host "Utilisateur créé: $result"
} catch {
    Write-Host "Erreur: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "Vérification des utilisateurs:"
try {
    $result = aws --endpoint-url $endpoint iam list-users
    Write-Host "Utilisateurs: $result"
} catch {
    Write-Host "Erreur: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "=== Step 10 - Création queue SQS ==="
Write-Host "Création de la queue lecafe-orders:"
try {
    $result = aws --endpoint-url $endpoint sqs create-queue --queue-name lecafe-orders
    Write-Host "Queue créée: $result"
} catch {
    Write-Host "Erreur: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "Vérification des queues:"
try {
    $result = aws --endpoint-url $endpoint sqs list-queues
    Write-Host "Queues: $result"
} catch {
    Write-Host "Erreur: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "=== Test d'envoi de message SQS ==="
Write-Host "Envoi d'une commande test:"
$messageBody = '{"item": "Latte", "size": "large", "table": 7}'

try {
    $queueUrl = aws --endpoint-url $endpoint sqs get-queue-url --queue-name lecafe-orders --query "QueueUrl" --output text
    $result = aws --endpoint-url $endpoint sqs send-message --queue-url $queueUrl --message-body $messageBody
    Write-Host "Message envoyé: $result"
} catch {
    Write-Host "Erreur: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "=== Lab 00 terminé! ==="
