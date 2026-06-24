#!/usr/bin/env bash
# install_tomcat.sh
# Downloads, extracts, and starts Apache Tomcat 9 on an EC2 instance.
# Run with: ./install_tomcat.sh  (from the home directory, e.g. /home/ec2-user)

set -euo pipefail

TOMCAT_VERSION="9.0.73"
TOMCAT_DIR="apache-tomcat-${TOMCAT_VERSION}"
TOMCAT_URL="https://dlcdn.apache.org/tomcat/tomcat-9/v${TOMCAT_VERSION}/bin/${TOMCAT_DIR}.tar.gz"

echo ">>> Downloading Tomcat ${TOMCAT_VERSION}..."
wget "${TOMCAT_URL}"

echo ">>> Extracting..."
tar -xvf "${TOMCAT_DIR}.tar.gz"

echo ">>> Starting Tomcat..."
chmod +x "${TOMCAT_DIR}/bin/"*.sh
"${TOMCAT_DIR}/bin/startup.sh"

echo ""
echo ">>> Tomcat installed at: $(pwd)/${TOMCAT_DIR}"
echo ">>> Next steps:"
echo "1. Edit ${TOMCAT_DIR}/conf/server.xml to change the connector port to 9090"
echo "   (see config/server.xml.template in this repo)."
echo "2. Edit ${TOMCAT_DIR}/conf/tomcat-users.xml to add manager users"
echo "   (see config/tomcat-users.xml.template)."
echo "3. Edit ${TOMCAT_DIR}/webapps/manager/META-INF/context.xml to allow manager access"
echo "   (see config/context.xml.template)."
echo "4. Open port 9090 in this instance's Security Group."
echo "5. Restart Tomcat: cd ${TOMCAT_DIR}/bin && ./shutdown.sh && ./startup.sh"
