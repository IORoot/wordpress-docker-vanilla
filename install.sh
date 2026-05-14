#!/bin/bash

NAME=$1

if [ -z "$NAME" ]; then
  echo "Usage: $0 <wordpress-container-name>"
  exit 1
fi


curl -s http://localhost:8100/wp-admin/install.php?step=1;

curl -s -o /dev/null http://localhost:8100/wp-admin/install.php?step=2 \
          --data-urlencode "weblog_title=Test" \
          --data-urlencode "user_name=admin" \
          --data-urlencode "admin_password=password" \
          --data-urlencode "admin_password2=password" \
          --data-urlencode "admin_email=admin@example.com" \
          --data-urlencode "Submit=Install+WordPress"


## Plugins

### Install dependencies
docker exec $(docker ps -q --filter "name=${NAME}") bash -c "apt-get update && apt-get install -y wget unzip"
docker exec $(docker ps -q --filter "name=${NAME}") bash -c "curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && chmod +x wp-cli.phar && mv wp-cli.phar /usr/local/bin/wp"


### Install Plugins
tar -xzvf plugins/plugins.tar.gz -C plugins/
docker exec $(docker ps -q --filter "name=${NAME}") bash -c "wp plugin activate revslider real-media-library advanced-custom-fields-pro --allow-root"

### Theme
docker cp ./theme/slider $(docker ps -q --filter "name=${NAME}"):/var/www/html/wp-content/themes/skeleton
docker exec $(docker ps -q --filter "name=${NAME}") bash -c "wp theme activate twentytwentyfive --allow-root"
#docker exec $(docker ps -q --filter "name=${NAME}") bash -c "wp theme activate skeleton --allow-root" 


## Turn off admin toolbar
docker exec $(docker ps -q --filter "name=${NAME}") bash -c "wp user meta update 1 show_admin_bar_front false  --allow-root" 
