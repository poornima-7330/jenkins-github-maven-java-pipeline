#!/usr/bin/env bash
# install_jenkins.sh
# Installs Java + Jenkins on an Amazon Linux 2 EC2 instance.
# Run with: sudo ./install_jenkins.sh

set -euo pipefail

echo ">>> Adding Jenkins repo to YUM..."
wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key

echo ">>> Upgrading system packages..."
yum upgrade -y

echo ">>> Installing Java (OpenJDK 11)..."
amazon-linux-extras install java-openjdk11 -y
java -version

echo ">>> Installing Jenkins..."
yum install jenkins -y

echo ">>> Enabling and starting Jenkins..."
systemctl enable jenkins
systemctl start jenkins
systemctl status jenkins --no-pager

echo ""
echo ">>> Jenkins installed. Next steps:"
echo "1. Open port 8080 in this instance's Security Group (Custom TCP, 8080)."
echo "2. Visit http://<EC2-PUBLIC-IP>:8080 in your browser."
echo "3. Get the initial admin password with:"
echo "     sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
