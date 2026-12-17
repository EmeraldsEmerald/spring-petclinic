pipeline {
    agent {
        label 'docker-agent'
    }

    stages {
        stage('Build') {
            steps {
                sh 'echo "Hello, ephemeral agent here!"'
                sh 'java -version'
            }
        }
    }
}