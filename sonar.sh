
#!/bin/bash

set -e

# ==========================================
# SonarQube 26.9 Installation Script
# ==========================================

SONAR_VERSION="26.9.0.129388"
SONAR_DIR="/opt/sonarqube-${SONAR_VERSION}"
ZIP_FILE="/opt/sonarqube-${SONAR_VERSION}.zip"
SONAR_SCRIPT="${SONAR_DIR}/bin/linux-x86-64/sonar.sh"

echo "=========================================="
echo " Installing SonarQube ${SONAR_VERSION}"
echo "=========================================="

# 1. Update system and install dependencies
echo "[1/8] Installing dependencies..."

sudo dnf update -y
sudo dnf install -y wget unzip java-21-amazon-corretto-devel

# 2. Verify Java
echo "[2/8] Checking Java version..."

java -version
javac -version

# 3. Download SonarQube
echo "[3/8] Downloading SonarQube..."

cd /opt

if [ ! -f "$ZIP_FILE" ]; then
    sudo wget \
    "https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-${SONAR_VERSION}.zip" \
    -O "$ZIP_FILE"
else
    echo "SonarQube archive already exists."
fi

# 4. Extract SonarQube
echo "[4/8] Extracting SonarQube..."

if [ ! -d "$SONAR_DIR" ]; then
    sudo unzip "$ZIP_FILE" -d /opt
else
    echo "SonarQube directory already exists."
fi

# 5. Create SonarQube user
echo "[5/8] Creating sonar user..."

if ! id sonar >/dev/null 2>&1; then
    sudo useradd -m -s /bin/bash sonar
fi

# 6. Set ownership and permissions
echo "[6/8] Configuring permissions..."

sudo chown -R sonar:sonar "$SONAR_DIR"

# Allow directory traversal without exposing file contents
sudo chmod 755 /opt
sudo chmod 755 "$SONAR_DIR"
sudo chmod 755 "$SONAR_DIR/bin"
sudo chmod 755 "$SONAR_DIR/bin/linux-x86-64"

# Keep SonarQube files restricted to the sonar user
sudo chmod -R go-rwx "$SONAR_DIR"

# Restore required directory traversal permissions
sudo chmod 755 "$SONAR_DIR"
sudo chmod 755 "$SONAR_DIR/bin"
sudo chmod 755 "$SONAR_DIR/bin/linux-x86-64"

# Make startup script executable
if [ ! -f "$SONAR_SCRIPT" ]; then
    echo "ERROR: sonar.sh not found!"
    sudo find "$SONAR_DIR/bin" -name sonar.sh
    exit 1
fi

sudo chmod 755 "$SONAR_SCRIPT"

# 7. Start SonarQube
echo "[7/8] Starting SonarQube..."

sudo -u sonar "$SONAR_SCRIPT" start

# 8. Wait and check status
echo "[8/8] Waiting for SonarQube startup..."

sleep 20

sudo -u sonar "$SONAR_SCRIPT" status

# Display logs
echo ""
echo "=========================================="
echo " SonarQube Installation Completed"
echo "=========================================="

echo "Installation Directory: $SONAR_DIR"
echo "SonarQube URL: http://YOUR_SERVER_PUBLIC_IP:9000"
echo "Logs Directory: $SONAR_DIR/logs"

echo ""
echo "Checking port 9000..."

sudo ss -lntp | grep ':9000' || true

echo ""
echo "Recent SonarQube logs:"

sudo tail -30 "$SONAR_DIR/logs/sonar.log" || true

echo ""
echo "Installation script finished."



----------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------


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
