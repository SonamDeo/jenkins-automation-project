
pipeline {
    agent any

    stages {

        stage('Checkout') {
            steps {
                echo 'Source code is available in Jenkins workspace'
            }
        }

        stage('Build') {
            steps {
                echo 'Starting build process'
                sh 'pwd'
                sh 'ls -la'
            }
        }

        stage('Verify') {
            steps {
                echo 'Checking Git version'
                sh 'git --version'
            }
        }
    }

    post {
        success {
            echo 'Pipeline completed successfully!'
        }

        failure {
            echo 'Pipeline failed!'
        }
    }
}

