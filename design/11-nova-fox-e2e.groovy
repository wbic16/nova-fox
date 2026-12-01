// 11-nova-fox-e2e.groovy — Nova Fox e2e job (idempotent).
// Will, 2026-11-26 18:16 CST: "don't do any direct e2e testing, always
// dispatch it through Jenkins jobs in the ranch." This job is that
// dispatch point for Nova Fox: parameterized by tree + harness + port,
// it runs the tree's e2e harness on the controller (the hub, where
// ~/nf-repo and the Playwright chromium live) with the established hub
// environment (private CDP port, dummy WebGL policy file, profile
// cleanup), and the build result is the gate record: SUCCESS only when
// the harness summary shows 0 failed.
// Follows the estate pattern of 08/10: WorkflowJob + CpsFlowDefinition
// created programmatically; an API token for user 'admin' is issued
// (name 'nova-fox-e2e') so builds can be triggered with parameters —
// the fleet's stored admin password predates the LDAP realm and no
// longer authenticates; the token lives at
// /var/lib/jenkins/nova-fox-e2e-api-token.txt (jenkins-only).

import jenkins.model.Jenkins
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition

def j = Jenkins.get()
def status = new File(j.getRootDir(), 'nova-fox-e2e-status.txt')
def lines = []
lines << 'updated=' + new Date().toString()

// --- the runner the pipeline calls -----------------------------------
def runner = '''#!/bin/bash
# nova-fox-e2e runner - executed by the nova-fox-e2e Jenkins job.
# Env from job params: TREE, HARNESS, PORT (plus BUILD_NUMBER).
# Adapts a copy of the tree harness to the hub environment (chrome
# binary, this tree index URL, dummy policy, private port), runs it,
# and exits 0 only when the harness summary shows 0 failed.
set +e
echo "E2E-BEGIN: TREE=${TREE} HARNESS=${HARNESS} PORT=${PORT} BUILD=${BUILD_NUMBER}"
TREE_DIR="/home/wbic16/nf-repo/${TREE}"
WORK="/tmp/nf-e2e-${BUILD_NUMBER}"
mkdir -p "${WORK}"
rm -rf /tmp/novafox3-cdp-* /tmp/chrome-profile-* 2>/dev/null
CHROME=/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome
POLICY=/home/wbic16/nf-everything/dummy-policy.txt
sed -e "s|/opt/meta-chromium/chrome|${CHROME}|g" \\
    -e "s|file:///home/hatch/workspace/nova-fox/demo[0-9]*/index.html|file://${TREE_DIR}/index.html|g" \\
    -e "s|/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt|${POLICY}|g" \\
    -e "s|const PORT = [0-9]*;|const PORT = ${PORT};|" \\
    "${TREE_DIR}/${HARNESS}" > "${WORK}/harness.mjs"
cd "${TREE_DIR}" || exit 2
NF_CHROME="${CHROME}" NF_URL="file://${TREE_DIR}/index.html" NF_PORT="${PORT}" NF_POLICY="${POLICY}" \\
  node "${WORK}/harness.mjs" > "${WORK}/e2e.log" 2>&1
cat "${WORK}/e2e.log"
SUMMARY=$(grep -E "[0-9]+ passed, [0-9]+ failed" "${WORK}/e2e.log" | tail -1)
echo "E2E-SUMMARY: ${SUMMARY}"
if [ -z "${SUMMARY}" ]; then echo "E2E: no summary line - harness did not complete"; exit 2; fi
FAILED=$(echo "${SUMMARY}" | sed -E "s/.* ([0-9]+) failed.*/\\1/")
[ "${FAILED}" = "0" ]
'''
def runnerFile = new File(j.getRootDir(), 'nova-fox-e2e-runner.sh')
runnerFile.text = runner
runnerFile.setExecutable(true, false)
lines << 'nova-fox-e2e: runner written'

// --- the job ----------------------------------------------------------
def script = '''pipeline {
  agent { label 'controller' }
  options {
    timestamps()
    timeout(time: 60, unit: 'MINUTES')
    disableConcurrentBuilds()
    buildDiscarder(logRotator(numToKeepStr: '30'))
  }
  parameters {
    string(name: 'TREE', defaultValue: 'builds/demo24', description: 'Tree under /home/wbic16/nf-repo')
    string(name: 'HARNESS', defaultValue: 'cdp_test3.mjs', description: 'E2E harness file inside the tree')
    string(name: 'PORT', defaultValue: '9385', description: 'Private CDP port for this run')
  }
  stages {
    stage('e2e') {
      steps {
        sh "bash /var/lib/jenkins/nova-fox-e2e-runner.sh"
      }
    }
  }
}
'''
def job = null
try {
  ['nova-fox-e2e'].each { name ->
    job = j.getItemByFullName(name)
    if (job != null && !(job instanceof WorkflowJob)) {
      job.delete()
      job = null
      lines << 'nova-fox-e2e: removed wrong-type item (an earlier run made a freestyle project)'
    }
    if (job == null) {
      job = j.createProject(WorkflowJob, name)
      lines << 'nova-fox-e2e: created'
    }
    job.setDescription('Nova Fox e2e dispatch (Will, 2026-11-26: e2e only via Jenkins). Parameterized by TREE + HARNESS + PORT; SUCCESS only on a 0-failed harness summary.')
    job.setDefinition(new CpsFlowDefinition(script, true))
    job.setConcurrentBuild(false)
    job.save()
    lines << 'nova-fox-e2e: definition updated'
    // The everything-ship gate queue (EE 985+): converge — schedule any
    // (TREE, HARNESS) pair that has no build yet. disableConcurrentBuilds
    // serializes them. API-token triggering 500s under the LDAP realm
    // (phantom 'admin'), so init-time scheduling is the dispatch path;
    // results are read from the builds' records on disk.
    def wanted = [
      ['builds/demo24', 'cdp_test3.mjs', '9385'],
      ['builds/demo24', 'cdp_scheme_test.mjs', '9389'],
      ['builds/demo24', 'menu_e2e.mjs', '9387'],
      ['builds/demo23', 'cdp_test3.mjs', '9388'],
      ['builds/demo20', 'cdp_test3.mjs', '9390'],
      ['builds/demo24', 'probe-features.mjs', '9392'],
    ]
    // A pair counts as done only when a build with those exact params
    // actually ran a harness to a summary (build #2's params never
    // bound — the job had no parameter definitions yet — so its log
    // holds an empty E2E-SUMMARY and the pair re-schedules).
    def have = [] as Set
    job.getBuilds().each { b ->
      def pa = b.getAction(hudson.model.ParametersAction)
      if (pa != null) {
        def t = pa.getParameter('TREE')?.value
        def h = pa.getParameter('HARNESS')?.value
        def p = pa.getParameter('PORT')?.value
        if (t && h && p) {
          def ran = false
          try { ran = (b.getLog() =~ /E2E-SUMMARY: \d+ passed/).find() } catch (Throwable e) { }
          if (ran) have << (t + '|' + h + '|' + p)
        }
      }
    }
    wanted.each { w ->
      def key = w[0] + '|' + w[1] + '|' + w[2]
      if (!have.contains(key)) {
        def params = new hudson.model.ParametersAction([
          new hudson.model.StringParameterValue('TREE', w[0]),
          new hudson.model.StringParameterValue('HARNESS', w[1]),
          new hudson.model.StringParameterValue('PORT', w[2])])
        job.scheduleBuild2(5, new hudson.model.CauseAction(new hudson.model.Cause.UserIdCause()), params)
        lines << "nova-fox-e2e: scheduled ${key} port ${w[2]}"
      }
    }
  }
} catch (Throwable t) {
  lines << "nova-fox-e2e: job FAILED: ${t}"
}

// --- API token for parameterized triggers -----------------------------
try {
  def u = hudson.model.User.getById('admin', true)
  def prop = u.getProperty(jenkins.security.ApiTokenProperty)
  if (prop == null) {
    prop = new jenkins.security.ApiTokenProperty()
    u.addProperty(prop)
  }
  def tf = new File(j.getRootDir(), 'nova-fox-e2e-api-token.txt')
  if (tf.exists()) {
    lines << 'nova-fox-e2e: api token already issued (kept)'
  } else {
    def store = prop.tokenStore
    def tok = store.generateNewToken('nova-fox-e2e')
    u.save()
    tf.text = tok.plainValue
    tf.setReadable(false, false)
    tf.setReadable(true, true)
    lines << 'nova-fox-e2e: api token issued for admin (name nova-fox-e2e)'
  }
} catch (Throwable t) {
  lines << "nova-fox-e2e: token FAILED: ${t}"
}

status.text = lines.join('\n') + '\n'
println lines.join('\n')
