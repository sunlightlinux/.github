// The offline checks of the organization profile on Sunlight, run by the
// Jenkins Organization Folder of sunlightlinux on every branch and pull
// request of this repository that carries this file.
//
// It runs the job "lists, links, templates" of
// .github/workflows/check-org.yml: .github/scripts/check-org.sh with no
// argument. The --external job and check-claims.yml stay on GitHub only:
// they need the job's token (and an API key), which the agents do not
// have.
//
// The agent needs bash, git, python3 and GNU grep, awk and sed.

// Tells ntfy how a run ended. The topic is the secret, so the whole URL
// (https://ntfy.sh/<topic>) is the Jenkins credential "ntfy-url", a secret
// text. Without the credential, or when the message cannot be sent, the
// log says so and the result of the run stays what it was.
def ntfy(String what, String priority, String tags) {
    try {
        withCredentials([string(credentialsId: 'ntfy-url', variable: 'NTFY_URL')]) {
            withEnv(["NTFY_WHAT=${what}", "NTFY_PRIORITY=${priority}", "NTFY_TAGS=${tags}"]) {
                sh '''
                    curl -fsS -m 15 -o /dev/null \
                        -H "Title: $JOB_NAME #$BUILD_NUMBER $NTFY_WHAT" \
                        -H "Priority: $NTFY_PRIORITY" -H "Tags: $NTFY_TAGS" \
                        -H "Click: $BUILD_URL" \
                        -d "$BUILD_URL" "$NTFY_URL"
                '''
            }
        }
    } catch (err) {
        echo "ntfy: not sent (${err})"
    }
}

pipeline {
    // Either build machine: nothing here touches the slpkgs trees.
    agent { label 'sunlight || sunlight2' }

    options {
        timestamps()
        timeout(time: 10, unit: 'MINUTES')
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '50'))
    }

    // The checks look for typographic quotes with grep -P '\x{201C}'; in
    // the agent's default C locale grep rejects that pattern, and the
    // check passes without having looked.
    environment {
        LC_ALL = 'C.UTF-8'
    }

    stages {
        stage('Lists, links, templates') {
            steps {
                sh '.github/scripts/check-org.sh'
            }
        }
    }

    // A message when a run fails, and one when the next good run follows it.
    post {
        failure {
            script { ntfy('failed', 'high', 'x') }
        }
        fixed {
            script { ntfy('is fixed', 'default', 'white_check_mark') }
        }
    }
}
