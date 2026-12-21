pipeline {
    agent {
        docker { image 'myjenkins:2.595' }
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