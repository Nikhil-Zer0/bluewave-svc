pipeline {
  agent {
    docker {
      image 'docker:24.0.5'          // docker CLI image
      args  '--entrypoint=""'       // use shell
    }
  }

  environment {
    // point docker client to host Docker daemon (Docker Desktop exposes host.docker.internal)
    DOCKER_HOST = "tcp://host.docker.internal:2375"
    IMAGE_NAME = "bluewave-svc:1"
    CONTAINER_NAME = "bluewave-svc"
    PORT = "12016"
  }

  stages {
    stage('Checkout') {
      steps {
        echo "Checking out repository..."
        checkout scm
      }
    }

    stage('Pre-check Docker') {
      steps {
        echo "Checking Docker availability..."
        sh '''
          set -e
          if docker version >/dev/null 2>&1; then
            echo "Docker available."
          else
            echo "ERROR: Docker is not available. Aborting pipeline."
            exit 1
          fi
        '''
      }
    }

    stage('Build image') {
      steps {
        echo "Building Docker image ${IMAGE_NAME}..."
        sh '''
          docker build -t "${IMAGE_NAME}" .
        '''
      }
    }

    stage('Stop old container (if exists)') {
      steps {
        sh '''
          if docker ps -a --format '{{.Names}}' | grep -w "${CONTAINER_NAME}" >/dev/null 2>&1; then
            echo "Stopping and removing existing container ${CONTAINER_NAME}..."
            docker rm -f "${CONTAINER_NAME}" || true
          else
            echo "No existing container to remove."
          fi
        '''
      }
    }

    stage('Run container') {
      steps {
        echo "Starting container ${CONTAINER_NAME} on port ${PORT}..."
        sh '''
          docker run -d --name "${CONTAINER_NAME}" -p ${PORT}:${PORT} "${IMAGE_NAME}"
          sleep 2
          docker ps --filter "name=${CONTAINER_NAME}" --format "table {{.Names}}\t{{.Image}}\t{{.Ports}}"
        '''
      }
    }

    stage('Smoke test') {
      steps {
        echo "Checking service health (curl to localhost:${PORT})..."
        sh '''
          if curl --fail --max-time 5 http://host.docker.internal:${PORT}/ >/dev/null 2>&1; then
            echo "Service responded on host.docker.internal:${PORT}"
          else
            echo "ERROR: Service did not respond. Failing."
            docker logs "${CONTAINER_NAME}" || true
            exit 1
          fi
        '''
      }
    }
  }

  post {
    success {
      echo "Build, image and container start succeeded."
    }
    failure {
      echo "Pipeline failed. See console log."
    }
  }
}
