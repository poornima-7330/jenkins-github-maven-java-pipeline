# Setup Guide: Jenkins Project 1 (GitHub + Maven + Java + Jenkins)

Single EC2 instance running both Jenkins and Tomcat. Jenkins pulls source from
GitHub, builds it with Maven, and deploys the WAR to Tomcat on the same box.

---

## Step 1 — Launch the EC2 Instance

1. Launch one EC2 instance (Amazon Linux 2 recommended).
2. Connect to it using MobaXTerm (or any SSH client).

---

## Step 2 — Install Jenkins

Run `scripts/install_jenkins.sh` as root/sudo, or follow manually:

```bash
sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
sudo yum upgrade -y

sudo amazon-linux-extras install java-openjdk11 -y
java -version

sudo yum install jenkins -y

sudo systemctl enable jenkins
sudo systemctl start jenkins
sudo systemctl status jenkins   # should show "active (running)"
```

**Open port 8080** in the EC2 security group: Instance → Security tab → Security
Group link → Inbound Rules → Add Rule → Custom TCP, 8080, source Anywhere (or your
IP) → Save.

**Finish setup in the browser:**
1. Visit `http://<EC2-PUBLIC-IP>:8080`.
2. Get the unlock password: `sudo cat /var/lib/jenkins/secrets/initialAdminPassword`
3. Install suggested plugins.
4. Create the first admin user.
5. Confirm the Jenkins URL → Save and Finish → Start using Jenkins.

---

## Step 3 — Install Tomcat on the SAME EC2 Instance

Run `scripts/install_tomcat.sh`, or follow manually:

```bash
sudo wget https://dlcdn.apache.org/tomcat/tomcat-9/v9.0.73/bin/apache-tomcat-9.0.73.tar.gz
tar -xvf apache-tomcat-9.0.73.tar.gz
cd apache-tomcat-9.0.73/bin
./startup.sh
```

### Move Tomcat off port 8080

Jenkins is already using 8080 on this instance, so Tomcat needs a different port.
Edit `apache-tomcat-9.0.73/conf/server.xml` (see `config/server.xml.template`) and
change the connector from port `8080` to `9090`.

**Open port 9090** in the security group the same way you opened 8080.

Restart Tomcat:
```bash
cd apache-tomcat-9.0.73/bin
./shutdown.sh
./startup.sh
```

Visit `http://<EC2-PUBLIC-IP>:9090` to confirm the Tomcat home page loads — you
should now be able to reach Jenkins (8080) and Tomcat (9090) on the same instance.

### Enable Tomcat manager access

Edit `apache-tomcat-9.0.73/webapps/manager/META-INF/context.xml` (see
`config/context.xml.template`) and change the Valve's `allow` pattern to `.*` so the
manager app isn't restricted to localhost-only.

### Configure Tomcat users

Edit `apache-tomcat-9.0.73/conf/tomcat-users.xml` (see
`config/tomcat-users.xml.template`) to add:
- A `manager-gui` user, for logging into the Manager UI yourself.
- An `admin-gui` user, for the Host Manager UI.
- A `manager-script` user — this is the one **Jenkins** will use to deploy WAR files
  programmatically (separate from the GUI users).

> Replace every `CHANGE_ME` placeholder with a real, strong password. Don't commit
> real passwords to GitHub.

Restart Tomcat once more to apply, then confirm by logging into Server Status in
the browser with your `admin` credentials.

### Install Git

Jenkins needs Git to pull from GitHub:
```bash
sudo yum install git -y
```

**Port summary on this single instance:**
- Jenkins → `8080`
- Tomcat → `9090`

---

## Step 4 — Configure and Create the Jenkins Job

### 4.1 Install the "Deploy to container" plugin

Jenkins Dashboard → Manage Jenkins → Manage Plugins → Available Plugins → search
"Deploy to container" → check it → Install without restart.

### 4.2 Add JDK, Git, and Maven in Global Tool Configuration

Jenkins Dashboard → Manage Jenkins → Global Tool Configuration → add entries for
JDK, Git, and Maven (name it e.g. `Maven3` to match the `Jenkinsfile` in this repo).

### 4.3 Create the job

**Option A — Freestyle project:**
1. New Item → Freestyle project.
2. Source Code Management → Git → your GitHub repo URL, e.g.
   `https://github.com/<your-username>/<your-repo>.git`
3. Build → Invoke top-level Maven targets → Goals: `clean package`.
4. Post-build Actions → Deploy WAR/EAR to a container:
   - WAR/EAR files: `**/*.war`
   - Container: Tomcat 9.x
   - Manager URL: `http://<EC2-PUBLIC-IP>:9090/manager/text` (same instance — this
     just points back at localhost's public IP since both services run together)
   - Credentials: the `manager-script` user from Step 3
5. Save → Build Now to test.

**Option B — Pipeline job:** point a Pipeline job at this repo's `jenkins/Jenkinsfile`
instead of configuring the steps above by hand.

### 4.4 (Optional) Auto-trigger on push

Build Triggers → "GitHub hook trigger for GITScm polling", and add a webhook in your
GitHub repo settings pointing to `http://<EC2-PUBLIC-IP>:8080/github-webhook/`. From
then on, every push to GitHub triggers Jenkins to pull, build with Maven, and deploy
to Tomcat — all on the same EC2 instance — automatically.
