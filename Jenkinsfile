// Jenkinsfile
//
// Pipeline-as-code for Jenkins Project 1: GitHub + Maven + Java + Jenkins,
// with Jenkins and Tomcat both running on the same EC2 instance.
//
// Requires (configure in Jenkins first):
//   - JDK, Git, and Maven set up under "Global Tool Configuration" (tool name "Maven3")
//   - A Jenkins credential (Username/Password) for the Tomcat manager-script user,
//     referenced here by the ID "tomcat-deploy-creds"
//
// Update TOMCAT_URL and the GitHub repo URL below to match your setup.

pipeline {
    agent any

    tools {
        maven 'Maven3'
    }

    environment {
        // Same EC2 instance Jenkins is running on, just on Tomcat's port (9090)
        TOMCAT_URL = 'http://<EC2-PUBLIC-IP>:9090'
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main', url: 'https://github.com/<your-username>/<your-repo>.git'
            }
        }

        stage('Build & Package') {
            steps {
                sh 'mvn clean package'
            }
        }

        stage('Deploy to Tomcat') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'tomcat-deploy-creds',
                    usernameVariable: 'TOMCAT_USER',
                    passwordVariable: 'TOMCAT_PASS'
                )]) {
                    sh '''
                        WAR_FILE=$(find target -maxdepth 1 -name "*.war" | head -n 1)
                        echo "Deploying $WAR_FILE to $TOMCAT_URL"
                        curl -u "$TOMCAT_USER:$TOMCAT_PASS" \
                             -T "$WAR_FILE" \
                             "$TOMCAT_URL/manager/text/deploy?path=/app&update=true"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Build and deployment succeeded.'
        }
        failure {
            echo 'Build or deployment failed — check the console log above.'
        }
    }
}
