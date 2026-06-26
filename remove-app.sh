#!/bin/bash
echo "Removed app."
docker rm -f my_web_server my_database
docker network rm my_app_network
docker volume rm my_app_data_volume
