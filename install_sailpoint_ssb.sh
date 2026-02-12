#!/bin/bash

set -e

# Set variables
IIQ_VERSION="8.5"
#IIQ_P2="8.4p2"
POSTGRES="/app/stage/postgresql-42.7.4.jar"
TOMCAT_DIR="/opt/tomcat"
IIQ_HOME="${TOMCAT_DIR}/webapps/identityiq"
CATALINA_HOME="${TOMCAT_DIR}"
#DB_HOST="localhost"
DB_HOST="abms-dev-4"
DB_NAME="postgres"
DB_USER="postgres"
DB_PASS="postgres"

# Extract IdentityIQ
cp /app/SSB/build/deploy/identityiq.war $CATALINA_HOME/webapps 
echo "Copied WAR file to webapps"

# Shutdown Tomcat
sudo systemctl stop tomcat
echo "Stopped Tomcat"

# Start Tomcat
sudo systemctl start tomcat
echo "Starting Tomcat"

while true; do
   if [ -d "${TOMCAT_DIR}/webapps/identityiq/WEB-INF/lib" ]; then
      echo "WEB-INF/lib confirmed"
      break
   else
      echo "Directory does not yet exist"
      sleep 10
   fi
done

# Configure database
cp $POSTGRES $IIQ_HOME/WEB-INF/lib
psql -U ${DB_USER} -d ${DB_NAME} -h ${DB_HOST} -w -f ${IIQ_HOME}/WEB-INF/database/create_identityiq_tables-${IIQ_VERSION}.postgresql
#psql -U ${DB_USER} -d ${DB_NAME} -h ${DB_HOST} -w -f ${IIQ_HOME}/WEB-INF/database/upgrade_identityiq_tables-${IIQ_P2}.postgresql

# Shutdown Tomcat
echo "Stopping Tomcat"
sudo systemctl stop tomcat
echo "Stopped Tomcat"

# Initialize IdentityIQ
cd ${IIQ_HOME}/WEB-INF/bin
chmod +x iiq
./iiq console << EOF
import init.xml
import init-lcm.xml
exit
EOF

# Start Tomcat
echo "Starting Tomcat"
sudo systemctl start tomcat

echo "SailPoint IdentityIQ ${IIQ_VERSION} installation complete. Access at http://localhost:8080/identityiq"
