pipeline {
    agent {
        docker { image 'clipse-temurin:25-jre-noble' }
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