#!/bin/bash
cd app
docker build -t log-app:latest .
cd ..

minikube start
minikube image load log-app:latest

minikube kubectl -- apply -f k8s/configmap.yaml
minikube kubectl -- apply -f k8s/pod.yaml
minikube kubectl -- apply -f k8s/deployment.yaml
minikube kubectl -- apply -f k8s/service.yaml
minikube kubectl -- apply -f k8s/cronjob.yaml

kubectl rollout status deployment/log-app-deployment
