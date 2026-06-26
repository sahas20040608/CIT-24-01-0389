#!/bin/bash
echo "Running app ..."

docker run -d \
  --name my_database \
  --network my_app_network \
  --restart on-failure \
  -e MYSQL_ROOT_PASSWORD=mysecretpassword \
  -v my_app_data_volume:/var/lib/mysql \
  mysql:8.0

docker run -d \
  --name my_web_server \
  --network my_app_network \
  --restart on-failure \
  -p 5000:80 \
  nginx:latest

echo "The app is available at http://localhost:5000"
