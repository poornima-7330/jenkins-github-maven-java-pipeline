#!/usr/bin/env bash
# configure_tomcat.sh
# Restarts Tomcat after configuration changes (server.xml, context.xml, tomcat-users.xml).
# Usage: ./configure_tomcat.sh /path/to/apache-tomcat-9.0.73

set -euo pipefail

TOMCAT_HOME="${1:-./apache-tomcat-9.0.73}"

if [[ ! -d "${TOMCAT_HOME}/bin" ]]; then
  echo "Error: ${TOMCAT_HOME} doesn't look like a Tomcat install (no bin/ folder found)."
  echo "Usage: ./configure_tomcat.sh /path/to/apache-tomcat-9.0.73"
  exit 1
fi

echo ">>> Shutting down Tomcat..."
"${TOMCAT_HOME}/bin/shutdown.sh" || true
sleep 3

echo ">>> Starting Tomcat..."
"${TOMCAT_HOME}/bin/startup.sh"

echo ">>> Done. Tomcat should now be reachable on the configured port (default 9090 in this project)."
