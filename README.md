# Jenkins Project 1 — GitHub + Maven + Java + Jenkins

CI pipeline where Jenkins, running on a single EC2 instance, pulls Java source code
from a GitHub repo, builds and packages it into a WAR file with Maven, and deploys
it to a Tomcat server running on that **same** EC2 instance.

```
GitHub Account (Java source / .war)  --->  Jenkins Job (on EC2)  --->  Tomcat (on EC2)
                                            build with Maven           deploy WAR
```

This is the single-instance version of the pipeline: Jenkins and Tomcat both live on
one EC2 box, with Tomcat moved to a different port so the two don't collide.

## Architecture

| Component | Role                                | Runs on        | Port |
|-----------|--------------------------------------|-----------------|------|
| GitHub    | Source code repository               | —               | —    |
| Jenkins   | Pulls source, builds & deploys       | EC2 Instance    | 8080 |
| Maven     | Compiles & packages the code as WAR  | EC2 Instance    | —    |
| Tomcat    | Hosts the deployed web app           | EC2 Instance    | 9090 |

Jenkins and Tomcat both default to port 8080. Since they're on the same instance,
Tomcat is moved to **9090** so both can run side by side.

## Repository Structure

```
.
├── README.md                       This file
├── docs/
│   └── SETUP_GUIDE.md              Full step-by-step walkthrough
├── scripts/
│   ├── install_jenkins.sh          Installs Java + Jenkins on the EC2 instance
│   ├── install_tomcat.sh          Downloads, extracts, and starts Tomcat 9
│   └── configure_tomcat.sh        Helper to restart Tomcat after config changes
├── config/
│   ├── server.xml.template        Tomcat connector config (port 9090)
│   ├── context.xml.template       Allows manager app access from any IP
│   └── tomcat-users.xml.template  Tomcat users incl. manager-script role for Jenkins
├── jenkins/
│   └── Jenkinsfile                 Pipeline-as-code job definition (build + deploy)
└── maven-app/                      Sample Java web app (Maven, packaged as WAR)
    ├── pom.xml
    └── src/main/
        ├── java/com/example/app/HelloServlet.java
        └── webapp/
            ├── index.jsp
            └── WEB-INF/web.xml
```

## Quick Start

1. **Launch one EC2 instance** (Amazon Linux 2) and connect via SSH/MobaXTerm.
2. **Install Jenkins**: `scripts/install_jenkins.sh`, then open port 8080 in the
   security group and finish setup in the browser.
3. **Install Tomcat on the same instance**: `scripts/install_tomcat.sh`, then apply
   the templates in `config/` to move it to port 9090 and enable manager access.
   Open port 9090 in the security group.
4. **In Jenkins**: install the *Deploy to container* plugin, set up JDK/Git/Maven in
   Global Tool Configuration, then create a job pointing at your fork of
   `maven-app/`, building with Maven and deploying to
   `http://<EC2-IP>:9090` via the `manager-script` Tomcat user.
5. Push a change to your GitHub repo — Jenkins pulls it, builds the WAR, and deploys
   it to Tomcat on the same instance, automatically.

Full step-by-step instructions are in [`docs/SETUP_GUIDE.md`](docs/SETUP_GUIDE.md).

## Security Note

The default credentials and open security-group rules referenced in this lab
(`tomcat/tomcat`, `admin/admin`, "Anywhere" access) are for a personal learning
sandbox only. Before using this anywhere shared or production-facing:
- Set strong, unique passwords in `tomcat-users.xml`.
- Restrict security group rules to known IPs rather than 0.0.0.0/0.
- Keep real credentials out of GitHub — only placeholders belong in this repo.
