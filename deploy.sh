#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

echo "=== Starting Minikube ==="
minikube start -p final-k8s --driver=docker --cpus=4 --memory=6144
kubectl config use-context final-k8s

echo "=== Deploying Configuration and Storage ==="
kubectl apply -f mysql-configmap.yaml
kubectl apply -f pv.yaml
kubectl apply -f pvc.yaml

echo "=== Deploying Servers ==="
kubectl apply -f jenkins-deployment.yaml
kubectl apply -f nexus-deployment.yaml
kubectl apply -f mysql-deployment.yaml
kubectl apply -f service.yaml

echo "=== Checking Application JAR ==="
if [ ! -s target/app.jar ]; then
    sh ./mvnw clean package -DskipTests
    cp target/helloworld-0.0.1-SNAPSHOT.jar target/app.jar
fi

echo "=== Building Webapp Image ==="
minikube -p final-k8s image build -t helloworld:v1 .

echo "=== Deploying Web Application ==="
kubectl apply -f webapp-deployment.yaml
kubectl rollout restart deployment/webapp

echo "=== Verifying Deployments ==="
for app in jenkins nexus mysql webapp; do
    kubectl rollout status deployment/$app --timeout=600s
done

echo "=== ConfigMaps ==="
kubectl get configmaps

echo "=== Deployments ==="
kubectl get deployments

echo "=== Services ==="
kubectl get services

echo "=== Pods ==="
kubectl get pods

echo "=== Persistent Storage ==="
kubectl get pv
kubectl get pvc

echo "=== Service Endpoints ==="
kubectl get endpointslices

echo "=== Deployment Completed Successfully ==="
