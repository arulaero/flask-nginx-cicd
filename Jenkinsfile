pipeline {
    agent any

    environment {
        IMAGE = "arulaero/flaskapp"
        TAG = "latest"
        VM_USER = "azureuser"
        VM_HOST = "4.229.234.155"
    }

    stages {

        stage('Clone Repo') {
            steps {
                checkout scm
            }
        }

        stage('Docker Login') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-creds',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    bat 'echo %DOCKER_PASS% | docker login -u %DOCKER_USER% --password-stdin'
                }
            }
        }

        stage('Docker Build') {
            steps {
                bat 'docker build -t %IMAGE%:%TAG% .'
            }
        }

        stage('Docker Push') {
            steps {
                bat 'docker push %IMAGE%:%TAG%'
            }
        }

        stage('Deploy to Azure VM') {
            steps {
                sshagent(['deploy-ssh']) {
                    sh """
                    ssh -o StrictHostKeyChecking=no ${VM_USER}@${VM_HOST} '
                        docker pull ${IMAGE}:${TAG} &&
                        docker stop flaskapp || true &&
                        docker rm flaskapp || true &&
                        docker run -d --name flaskapp -p 80:80 ${IMAGE}:${TAG}
                    '
                    """
                }
            }
        }
    }
}
