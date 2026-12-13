pipeline {
    agent any

    options {
        skipDefaultCheckout()
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build JAR') {
            steps {
                sh 'sh ./mvnw clean package -DskipTests'
                sh 'ls -lh target/*.jar'
                archiveArtifacts artifacts: 'target/*.jar'
            }
        }

        stage('Upload to Nexus') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'nexus-credentials',
                    usernameVariable: 'NEXUS_USER',
                    passwordVariable: 'NEXUS_PASS'
                )]) {
                    sh '''
                        set +x
                        curl --fail --show-error --silent \
                          -u "$NEXUS_USER:$NEXUS_PASS" \
                          --upload-file target/helloworld-0.0.1-SNAPSHOT.jar \
                          http://nexus:8081/repository/springboot-artifacts/helloworld-0.0.1-SNAPSHOT.jar
                        echo "JAR successfully uploaded to Nexus"
                    '''
                }
            }
        }
    }
}
