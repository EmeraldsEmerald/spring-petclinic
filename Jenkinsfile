pipeline {
    agent {
        label 'docker-agent'
    }

    stages {
        stage('Check') {
            steps {
                echo "Running on ${env.NODE_NAME}"

                sh 'java -version'
                sh 'whoami'
                sh 'hostname'
            }
        }
    }
}