#!/bin/bash
set -e

# Config for
DB_NAME="wordpress"
DB_USER="prayush"
DB_PASS="on"
DB_HOST="192.168.56.9"  
WP_DIR="/var/www/wordpress"

# installing apache2 and dependencies
sudo apt update -y
sudo apt install -y apache2 ghostscript libapache2-mod-php php php-bcmath php-curl php-imagick php-intl php-json php-mbstring php-mysql php-xml php-zip

# making directory and downloading wordpress
mkdir -p "$WP_DIR"
curl -L https://wordpress.org/latest.tar.gz | tar -xz -C /tmp
cp -a /tmp/wordpress/* "$WP_DIR"
cp "$WP_DIR/wp-config-sample.php" "$WP_DIR/wp-config.php"
chown -R www-data:www-data "$WP_DIR"

#creating wp-config.php and setting new config
sudo -u www-data sed -i "s/database_name_here/$DB_NAME/" $WP_DIR/wp-config.php
sudo -u www-data sed -i "s/username_here/$DB_USER/" $WP_DIR/wp-config.php
sudo -u www-data sed -i "s/password_here/$DB_PASS/" $WP_DIR/wp-config.php
sudo -u www-data sed -i "s/localhost/$DB_HOST/" $WP_DIR/wp-config.php

#adding AUTH keys 
SALTS=$(curl -s https://api.wordpress.org/secret-key/1.1/salt/) || exit 1
[ -z "$SALTS" ] && exit 1

sed -i "/AUTH_KEY/d;/SECURE_AUTH_KEY/d;/LOGGED_IN_KEY/d;/NONCE_KEY/d;/AUTH_SALT/d;/SECURE_AUTH_SALT/d;/LOGGED_IN_SALT/d;/NONCE_SALT/d" "$WP_DIR/wp-config.php"
echo "$SALTS" >> "$WP_DIR/wp-config.php"

# Configure Apache for WordPress
cat > /etc/apache2/sites-available/wordpress.conf <<EOF
<VirtualHost *:80>
    DocumentRoot $WP_DIR
    <Directory $WP_DIR>
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
EOF

sudo a2ensite wordpress
sudo a2dissite 000-default
sudo a2enmod rewrite
sudo systemctl reload apache2


#*****************END*****************
