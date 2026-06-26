# CCS3308 Virtualization and Containers - Assignment 1

## Deployment Requirements
* Docker engine
* Ubuntu/Linux environment (or WSL2 on Windows)

## Application Description
This project deploys a two-tier web application utilizing Docker containers. It consists of an Nginx web server acting as the front-end and a MySQL database acting as the back-end.

## Network and Volume Details
* **Virtual Network:** A custom Docker bridge network named `my_app_network` is utilized to allow seamless communication between the isolated web and database containers.
* **Named Volume:** A persistent Docker volume named `my_app_data_volume` is attached to the database. This ensures that database records maintain state and are preserved even if the database container is stopped or removed[cite: 1].

## Container List and Configuration
**1. Web Server Container (`my_web_server`)**
* **Role:** Serves the front-end application.
* **Image:** `nginx:latest`
* **Configuration:** Connected to `my_app_network`. It exposes internal port 80 and maps it to port 5000 on the host machine. Configured to automatically restart on failure.

**2. Database Container (`my_database`)**
* **Role:** Stores application data.
* **Image:** `mysql:8.0`
* **Configuration:** Connected to `my_app_network`. Uses the `my_app_data_volume` mapped to `/var/lib/mysql` to persist data. Configured with the `MYSQL_ROOT_PASSWORD` environment variable for access control and set to restart automatically on failure.

## Instructions
* **How to prepare:** Run `./prepare-app.sh` in the terminal to pull images, create the network, and create the volume.
* **How to run:** Run `./start-app.sh` to initialize the configured containers.
* **How to access:** Open a web browser and navigate to `http://localhost:5000`.
* **How to pause:** Run `./stop-app.sh` to halt the containers safely without destroying the persistent data.
* **How to delete:** Run `./remove-app.sh` to completely remove the containers, network, and volumes from your system.

## Example Workflow
```bash
# Create application resources
./prepare-app.sh
Preparing app

# Run the application
./start-app.sh
Running app ...
The app is available at http://localhost:5000

# Open a web browser and interact with the application

# Pause the application
./stop-app.sh
Stopping app

# Delete all application resources
./remove-app.sh
Removed app.
