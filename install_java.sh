#!/bin/bash

# Set variables
JAVA_VERSION="21"
JAVA_ARCHIVE="/app/stage/openjdk-21+35_linux-x64_bin.tar.gz"
INSTALL_DIR="/opt/java"
JAVA_HOME="$INSTALL_DIR/jdk-$JAVA_VERSION"

# Create installation directory
if [ -d "$INSTALL_DIR" ]; then
	echo "Java Installation $INSTALL_DIR already exists."
else	
	sudo mkdir -p $INSTALL_DIR
fi

#sudo chmod -R 755 $INSTALL_DIR

# Extract the archive to the installation directory
sudo tar -xzf $JAVA_ARCHIVE -C $INSTALL_DIR
sudo chmod -R 755 $INSTALL_DIR

# Update perms
sudo chown root:root "$JAVA_HOME/bin/java"
sudo chown root:root "$JAVA_HOME/bin/javac"

echo "Updating alternatives for Java..."
sudo alternatives --install /usr/bin/java java "$JAVA_HOME/bin/java" 1
sudo alternatives --install /usr/bin/javac javac "$JAVA_HOME/bin/javac" 1
sudo alternatives --set java "$JAVA_HOME/bin/java"
sudo alternatives --set javac "$JAVA_HOME/bin/javac"

# Set up environment variables
export JAVA_HOME=$JAVA_HOME
export PATH=$JAVA_HOME/bin:$PATH

# Verify installation
java --version

echo "OpenJDK $JAVA_VERSION has been installed and configured."
