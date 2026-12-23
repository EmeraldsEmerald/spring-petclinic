pipeline {
    agent {
        label 'docker-agent'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        IMAGE_NAME = 'spring-petclinic'
        MAIN_REGISTRY = 'http://nexus:8082'
        MR_REGISTRY = 'http://nexus:8083'
    }

    stages {
        stage('Init') {
            steps {
                script {
                    env.SHORT_COMMIT = env.GIT_COMMIT.take(12)
                    env.NEXUS_CREDENTIALS = 'nexus-docker-creds'
                    if (env.CHANGE_ID) {
                        env.REGISTRY = env.MR_REGISTRY
                    } else if (env.BRANCH_NAME == 'main') {
                        env.REGISTRY = env.MAIN_REGISTRY
                    }
                    else {
                        error("Wrong branch ${env.BRANCH_NAME}!")
                    }

                    env.IMAGE_TAG = "${env.IMAGE_NAME}:${env.SHORT_COMMIT}"
                }

                echo "Branch ${env.BRANCH_NAME}"
                echo "Commit ${env.GIT_COMMIT}"
                echo "Registry ${env.REGISTRY}"
                echo "Image ${env.IMAGE_TAG}"
            }
        }

        stage('Validate') {
            when {
                changeRequest()
            }

            stages {
                stage('Checkstyle') {
                    steps {
                        sh './gradlew checkstyleMain checkstyleTest --continue'
                    }

                    post {
                        always {
                            archiveArtifacts(artifacts: 'build/reports/checkstyle/**', allowEmptyArchive: false)
                        }
                    }
                }

                stage('PostgreSQL diagnosis') {
                    steps {
                        sh '''
                            docker compose version
                            docker compose up -d postgres
                            docker compose ps
                            docker compose port postgres 5432
                            docker inspect $(docker compose ps -q postgres) --format '{{(json.NetworkSettings.Ports)}}'
                        '''
                    }

                    post {
                        always {
                            sh 'docker compose down'
                        }
                    }
                }
                
                stage('Test') {
                    steps {
                        sh './gradlew test'
                    }

                    post {
                        always {
                            junit 'build/test-results/test/*.xml'
                        }
                    }
                }

                stage('Build App') {
                    steps {
                        sh './gradlew build -x test'
                    }
                }
            }
        }

        stage('Build Artifact') {
            steps {
                script {
                    docker.build(env.IMAGE_TAG)
                }
            }
        }

        stage('Push Artifact') {
            steps {
                script {
                    docker.withRegistry(env.REGISTRY, env.NEXUS_CREDENTIALS) {
                        docker.image(env.IMAGE_TAG).push()
                    }
                }
            }
            post {
                success {
                    echo "Successfully published ${env.IMAGE_TAG} to ${env.REGISTRY}!"
                }
                failure {
                    echo "Build failed for ${env.BRANCH_NAME}!"
                }
                cleanup {
                    script {
                        if (env.IMAGE_TAG && env.REGISTRY) {
                            def registry = env.REGISTRY.replaceFirst('^https?://', '')

                            sh """
                                docker image rm ${registry}/${env.IMAGE_TAG} || true
                                docker image rm ${env.IMAGE_TAG} || true
                            """
                        }
                    }
                }
            }
        }
    }
}