# BWAY-IIQ-Build
# IIQ-Build GitLab Project

#### Prerequisite User Setup - Perform as root

1) Add users to sudoers with following lines
```
sudo visudo
```

\#Allow root to run any commands anywhere 
``` 
root            ALL=(ALL)   NOPASSWD:ALL  
rick.cotton     ALL=(ALL)   NOPASSWD:ALL  
eddy.ferrara    ALL=(ALL)   NOPASSWD:ALL  
spadmin         ALL=(ALL)   NOPASSWD:ALL
```
#### Setup user for IIQ

1) Create user and profile 
```
sudo useradd -m spadmin

export JAVA_HOME=/opt/java/jdk-21
export ANT_HOME=/opt/apache-ant-1.10.15
export CATALINA_HOME=/opt/tomcat
export SPHOME=$CATALINA_HOME/webapps/identityiq

export PATH=$ANT_HOME/bin:$SPHOME/WEB-INF/bin:$JAVA_HOME/bin:$PATH
#export CLASSPATH=$SPHOME/WEB-INF/lib/identity.jar:$SPHOME/WEB-INF/lib/*:$SPHOME/WEB-INF/classes:$CLASSPATH

```

2) Set user password
```
sudo passwd spadmin
```

3) Make App Directory
```
sudo mkdir /app
```

4) Change ownership of dir to new user
```
sudo chown spadmin:spadmin /app
```
  

#### Setup Environment for IIQ as spadmin

1) Create stage folder
```
sudo mkdir /app/stage
```
2) Change ownership of stage folder
```
sudo chown spadmin:spadmin /app/stage
```
3) Ensure the following files exist in /app/stage:  
- install_java.sh  
- install_tomcat.sh   
- install_sailpoint_ssb.sh  
- openjdk-21+35_linux-x64_bin.tar.gz  
- apache-ant-1.10.15-bin.tar.gz  
- apache-tomcat-9.0.111.tar.gz  
- identityiq-8.5.zip  
- object-exporter-plugin-4.2.0.zip  
- postgresql-42.7.4.jar  
- ssb-v7.0.2.zip  

\#JRE installation  
4) Run java installation script
```
sudo /app/stage/install_java.sh
```
\#Application server installation  
5) Run tomcat installation script
```
sudo systemctl stop firewalld
sudo systemctl disable firewalld
sudo /app/stage/install_tomcat.sh
```
\#Verify application server running  
6) Check tomcat status
```
sudo systemctl status tomcat
```
\#Install ant for SSB builds  
7) Install apache ant into opt folder
```
sudo tar -xzvf /app/stage/apache-ant-1.10.15-bin.tar.gz -C /opt
```

#### Install PostgreSQL 17 - from PostgreSQL docs

1) Install Postgresql-17
```
sudo dnf install -y https://download.postgresql.org/pub/repos/yum/reporpms/EL-9-x86_64/pgdg-redhat-repo-latest.noarch.rpm
```

2) Disable postgresql before initialization
```
sudo dnf -qy module disable postgresql
```
3) Install postgresql-17 server
```
sudo dnf install -y postgresql17-server
```
4) Initialize the database
```
sudo /usr/pgsql-17/bin/postgresql-17-setup initdb
```
5) Enable postgresql-17
```
sudo systemctl enable postgresql-17
```
6) Start postgresql-17
```
sudo systemctl start postgresql-17
```
7) Verify connectivity to database using postgres user
```
sudo -u postgres psql
```
\#Set postgres user password in psql utility  
8) at prompt:  
postgres=# ```\password postgres```   
Enter new password for user "postgres": \<password value\>  
Enter it again: \<password value\>  


postgres=# ```CREATE ROLE spadmin LOGIN;```  
CREATE ROLE  
postgres=# ```\q```
  
\#PostgreSQL setup complete


#### Configure PostgreSQL for IIQ installation

\#Edit postgresql.conf  
1) Add listening addresses to postgresql.conf file
```
sudo vi /var/lib/pgsql/17/data/postgresql.conf  
```
\#Listen address  
```
listen_addresses = '0.0.0.0'  
```
\#Edit pg_hba.conf  
1) Add server IP to the pg_hba.conf file
```
sudo vi /var/lib/pgsql/17/data/pg_hba.conf  
```
\#Add the following lines:  
```
\#IPv4 local connections:  
host    all             all             127.0.0.1/32                    md5   
host    all             all             \<IPv4 address of host>/32     md5  
```
#Password file  
5) Create file .pgpass in the /home/spadmin directory of user spadmin
```
touch /home/spadmin/.pgpass
```
#Password values  
6) Add the following lines to file .pgpass
```
\<IIQ Hostname\>:5432:postgres:postgres:postgres  
\<IIQ Hostname\>:5432:identityiq:identityiq:identityiq  
\<IIQ Hostname\>:5432:identityiqah:identityiqah:identityiqah  
\<IIQ Hostname\>:5432:identityiqPlugin:identityiqPlugin:identityiqPlugin  
```
#Set permission  
7) Allow only owner to read/write file
```
sudo chmod 600 .pgpass  
```
#### Setup SailPoint Standard Services Build (SSB)

#Run build as spadmin user  
1) Change user to spadmin
```
sudo su - spadmin  
```
2) Create SSB directory for SSB build
```
mkdir /app/SSB  
```
  
3) Copy SSB zip into SSB dir
```
cp /app/stage/ssb-v7.0.2.zip /app/SSB  
```
 
4) Expand and unzip the SSB
```
unzip /app/SSB/ssb-v7.0.2.zip -d /app/SSB  
```
  
5) Copy build target files, SPTARGET is build name, i.e. sandbox
```
cp ~\/<SPTARGET\>.* /app/SSB
```

6) Set build script as executable 
```
chmod +x /app/SSB/build.*  
```

7) Set target environment
```
export SPTARGET=\<SPTARGET>  
```

8) Test the build to execute where result shoud be BUILD SUCCESSFUL  
```
/app/SSB/build.sh clean  
```
 
9) Copy IIQ installation file 
```
cp /app/stage/identityiq-8.5.zip /app/SSB/base/ga  
```

10) Copy database jar to lib  
```
cp /app/stage/postgresql-42.7.4.jar /app/SSB//web/WEB-INF/lib  
```

11) Build identityiq.war for deployment expectint BUILD SUCCESSFUL  
```
/app/SSB/build.sh war
```
  
12) Run install script to start SailPoint
```
/app/stage/install_sailpoint_ssb.sh  
```

