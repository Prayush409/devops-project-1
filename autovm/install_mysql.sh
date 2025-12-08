#!/bin/bash
set -e

#cofig
DB="wordpress"
USER="prayush"
PASS="on"
WP_HOST="192.168.56.8"

#install mysql
sudo apt update -y
sudo apt install -y mysql-server
sudo systemctl enable --now mysql

#allowing all remote mysql connations
sudo sed -i "s/^bind-address.*/bind-address = 0.0.0.0/" \
/etc/mysql/mysql.conf.d/mysqld.cnf

sudo systemctl restart mysql

#creating databse and user
sudo mysql -u root<<EOF
CREATE DATABASE IF NOT EXISTS $DB;
CREATE USER IF NOT EXISTS '$USER'@'$WP_HOST' IDENTIFIED BY '$PASS';
GRANT ALL PRIVILEGES ON $DB.* TO '$USER'@'$WP_HOST';
FLUSH PRIVILEGES;
EOF

#*******************END**************
