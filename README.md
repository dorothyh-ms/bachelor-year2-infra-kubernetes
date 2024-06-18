# High-level project view

This project contains the following folders: 
- `client`: contains files necessary to build and push an image for a container running a browser application
- `express_api`: contains files necessary to build and push an image for a container running a simple Express.js API
- `kubernetes`: contains yaml files defining the necessary objects to create 2 Minikube deployments, a corresponding service for each deployment, and an ingress mapping domains to the services

Running the `deploy.sh` script creates the two Minikube deployments and configures local access to them over HTTPS. The script opens a browser application that calls the API service over HTTPS and displays data from the API service. 

I chose to create 2 separate deployments for each service to follow the convention that microservices be separated in different deployments.


It is not necessary to run the scripts `create_client_image.sh` or `create_api_image.sh` before executing the `deploy.sh` script. `create_client_image.sh` and `create_api_image.sh` may be used to add the images to the user's own registry. The kubernetes deployments always pull from the `doratheexpl0rer` registry.

# Example usage:
Run the `deploy.sh` script from project root:

`> ./deploy.sh --name="Dora"`



# Kubernetes objects (see directory kubernetes)

## Client deployment - frontend.yaml
The client deployment creates a pod with a container from the registry doratheexpl0rer (image vite_client). The application is served with apache2. After pulling the image, Kubernetes injects a file ".env" (created when running the `deploy.sh` script), which is used to build the application. The compiled code is then moved to the /var/www/html directory, where apache can serve it.
The .env file contains a string that is displayed in the browser application.

## Client service - frontend-service.yaml
The client service is a NodePort service that exposes the client deployment on port 80.

## API deployment - backend.yaml
The api deployment creates a pod with a container from the registry doratheexpl0rer (image express_api). The `express_api` image is a multistage build - the compiled code from the build process is served with nginx. 

## API service - backend-service.yaml
The api service is a NodePort service that exposes the aformentioned api deployment on port 8090.

## Ingress - ingress.yaml
The ingress uses a TLS secret (created with a self-signed certificate that is generated in `deploy.sh`) to allow access to each service over HTTPS. The ingress allows access to the api service via the host api.infra3 on port 80. 
The ingress allows access to the client service via the host client.infra3 on port 8090. 

NOTE: it is assumed that NetworkManager is used for domain resolution as we use AlmaLinux in this class.

## ConfigMap

Running the `deploy.sh` script also creates a ConfigMap, but the yaml file for this ConfigMap is generated while running the script, so it is not included in the original project. The ConfigMap contains a name that the user passes as an argument while executing `deploy.sh`. Example: 

`> ./deploy.sh --name="Dora"`

The name is displayed in the browser application. 
