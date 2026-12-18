
#!/bin/bash

set -e

# Install required packages
sudo dnf update -y
sudo dnf install wget unzip java-21-amazon-corretto-devel -y

# Verify Java
java -version
javac -version

# Move to installation directory
cd /opt

# Download SonarQube if archive does not exist
if [ ! -f sonarqube-26.9.0.129388.zip ]; then
    sudo wget https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-26.9.0.129388.zip
fi

# Extract SonarQube if not already extracted
if [ ! -d sonarqube-26.9.0.129388 ]; then
    sudo unzip sonarqube-26.9.0.129388.zip
fi

# Create sonar user if it doesn't exist
id sonar &>/dev/null || sudo useradd -m sonar

# Set permissions
sudo chown -R sonar:sonar /opt/sonarqube-26.9.0.129388
sudo chmod -R u+rwX,go-rwx /opt/sonarqube-26.9.0.129388

# Start SonarQube as sonar user
sudo -u sonar /opt/sonarqube-26.9.0.129388/bin/linux-x86-64/sonar.sh start

# Check status
sleep 10
sudo -u sonar /opt/sonarqube-26.9.0.129388/bin/linux-x86-64/sonar.sh status

echo "SonarQube installation completed!"
echo "Check logs: /opt/sonarqube-26.9.0.129388/logs/sonar.log"


--------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------

#! /bin/bash
#Launch an instance with 9000 and t2.medium
cd /opt/
wget https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-26.9.0.129388.zip
unzip sonarqube-26.9.0.129388.zip
sudo dnf install java-21-amazon-corretto-devel -y
java -version
javac -version
useradd sonar
chown sonar:sonar sonarqube-26.9.0.129388 -R
chmod 777 sonarqube-26.9.0.129388 -R
su - sonar
cd /opt/sonarqube-26.9.0.129388
./bin/linux-x86-64/sonar.sh start
./bin/linux-x86-64/sonar.sh status
tail -f logs/sonar.log

#run this on server manually
#sh /opt/sonarqube-26.9.0.129388/bin/linux/sonar.sh start
#echo "user=admin & password=admin"
