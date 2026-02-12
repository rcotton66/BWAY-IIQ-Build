#!/bin/bash

set -e

# Set variables
IIQ_VERSION="8.5"
POSTGRES="/tmp/postgresql-42.7.4.jar"
TOMCAT_DIR="/opt/tomcat"
IIQ_HOME="${TOMCAT_DIR}/webapps/identityiq"
CATALINA_HOME="${TOMCAT_DIR}"
DB_NAME="postgres"
DB_USER="postgres"
DB_PASS="postgres"
DB_HOST="abms-dev-4"

# Drop database
psql -U ${DB_USER} -d ${DB_NAME} -h ${DB_HOST} -w -f ${IIQ_HOME}/WEB-INF/database/drop_identityiq_tables-${IIQ_VERSION}.postgresql

echo "SailPoint IdentityIQ Database ${IIQ_VERSION} Dropped"
