#!/bin/bash

istioctl install --set profile=demo -y
kubectl label namespace default istio-injection=enabled --overwrite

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

INGRESS_HOST=$(minikube ip)
INGRESS_PORT=$(kubectl -n istio-system get service istio-ingressgateway -o jsonpath='{.spec.ports[?(@.name=="http2")].nodePort}')
GATEWAY_URL="$INGRESS_HOST:$INGRESS_PORT"

kubectl apply -f istio/gateway.yaml
kubectl apply -f istio/destination-rule.yaml
kubectl apply -f istio/virtual-service.yaml