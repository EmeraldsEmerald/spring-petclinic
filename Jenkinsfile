pipeline {
    agent {
        label 'docker-agent'
    }

    stages {
        stage('Check Java') {
            steps {
                sh 'java -version'
                sh 'whoami'
                sh 'hostname'
            }
        }

        stage('Check Docker') {
            steps {
                sh 'docker version'
                sh 'docker buildx version'
                sh 'docker ps'
                sh 'docker network ls'
            }
        }

        stage('Verify execution') {
            steps {
                sh 'docker run --rm hello-world'
            }
        }
    }
}