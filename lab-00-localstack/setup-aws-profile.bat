@echo off
echo Configuration du profil AWS LocalStack...
echo.
echo test | aws configure --profile localstack set aws_access_key_id
echo test | aws configure --profile localstack set aws_secret_access_key
echo us-east-1 | aws configure --profile localstack set region
echo json | aws configure --profile localstack set output
echo.
echo Profil AWS configure!
echo.
echo Pour utiliser le profil:
echo set AWS_PROFILE=localstack
echo.
