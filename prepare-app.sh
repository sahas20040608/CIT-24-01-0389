#!/bin/bash
echo "Preparing app..."
docker network create my_app_network
docker volume create my_app_data_volume
docker pull nginx:latest
docker pull mysql:8.0
