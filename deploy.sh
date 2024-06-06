#!/bin/bash

#------------------------------------------------------------------------------
#- Name		: deploy.sh
#- Author	: Dorothy Modrall Sperling
#- Alias	: -
#- Commit	: Creates a simple kubernetes deployment and a corresponding service  
#- Descr	: 
#- Usage	: Takes one argument, a path to a directory
#------------------------------------------------------------------------------

if ! command -v kubectl &> /dev/null
then
    echo "Please install kubectl to run this script"
    exit 1
fi

if ! command -v minikube &> /dev/null
then
    echo "Please install minikube to run this script"
    exit 1
fi



#minikube start
cd kubernetes
kubectl apply -f backend.yaml
kubectl apply -f backend-service.yaml
url=`minikube service api --url`
xdg-open $url
