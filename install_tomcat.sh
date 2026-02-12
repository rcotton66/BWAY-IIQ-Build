#!/bin/bash

# Set variables
TOMCAT_VERSION="9.0.111"
TOMCAT_ZIP="/app/stage/apache-tomcat-${TOMCAT_VERSION}.tar.gz"
INSTALL_DIR="/opt" # General install location
TOMCAT_DIR="${INSTALL_DIR}/tomcat" # Symlink location
APACHE_DIR="/opt/apache-tomcat-${TOMCAT_VERSION}" # Actual Tomcat directory
TOMCAT_USER="spadmin"
JAVA_JDK="/opt/java/jdk-21"

# Extract Tomcat
echo "Extracting Tomcat from $TOMCAT_ZIP to $INSTALL_DIR"
tar -xvf "$TOMCAT_ZIP" -C "$INSTALL_DIR"

# Create Symbolic link
echo "Creating symbolic link from $APACHE_DIR to $TOMCAT_DIR"
ln -s "$APACHE_DIR" "$TOMCAT_DIR"
chown -h "$TOMCAT_USER:$TOMCAT_USER" "$TOMCAT_DIR"

# Set permissions
echo "Setting permissions for $TOMCAT_USER"
chown -R "$TOMCAT_USER:$TOMCAT_USER" "$APACHE_DIR"
chmod -R 755 "$APACHE_DIR"

# Create systemd service file
echo "Creating systemd service file /etc/systemd/system/tomcat.service"
cat << HERE >/etc/systemd/system/tomcat.service
[Unit]
Description=Apache Tomcat Web Application Container
After=network.target

[Service]
Type=forking
Environment=JAVA_HOME=$JAVA_JDK
Environment=CATALINA_PID=$TOMCAT_DIR/temp/tomcat.pid
Environment=CATALINA_HOME=$TOMCAT_DIR
Environment=CATALINA_BASE=$TOMCAT_DIR
Environment='CATALINA_OPTS=-Xms512M -Xmx1024M -server -XX:+UseParallelGC'
Environment='JAVA_OPTS=-Djava.awt.headless=true -Djava.security.egd=file:/dev/./urandom'

ExecStart=$TOMCAT_DIR/bin/startup.sh
ExecStop=$TOMCAT_DIR/bin/shutdown.sh

User=$TOMCAT_USER
Group=$TOMCAT_USER
UMask=0007
RestartSec=10
Restart=always

[Install]
WantedBy=multi-user.target

HERE

chmod 644 /etc/systemd/system/tomcat.service

# Reload systemd, enable and start Tomcat
echo "Reloading systemd daemon"
systemctl daemon-reload
echo "Enabling tomcat service"
systemctl enable tomcat
echo "Starting tomcat service"
systemctl start tomcat

echo "Tomcat installation completed. Service is enabled and started."
