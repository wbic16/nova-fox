#!/usr/bin/env python3
"""Generate submit-<job>.sh scripts that dispatch the nf-env setup through the
qexo stage-1 spool (~/qexo-dispatch/qexo-dispatch.py) on aletheia-core.
Payload files are base64-embedded into stage commands; all stage commands are
free of single/double quotes so quoting survives ssh -> shell -> python argv.
"""
import base64, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
SSH = ('ssh -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes '
       '-o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p" '
       'wbic16@100.88.154.1')
TASK = "27.7.6/9.8.9/7.8.13"

def b64(rel):
    with open(os.path.join(HERE, rel), "rb") as f:
        return base64.b64encode(f.read()).decode()

def install_stage(name, rel, dest, chmod=False):
    cmd = f"echo {b64(rel)} | base64 -d > {dest}"
    if chmod:
        cmd += f" && chmod +x {dest}"
    return (name, cmd)

JOBS = {
    "A": dict(title="nf-env A: scaffold environment scripts + template source",
              ram=1, stages=[
                  ("a0-dirs", "mkdir -p $HOME/nf-env/bin $HOME/nf-env/areas $HOME/nf-env/registry $HOME/nf-env/jenkins"),
                  install_stage("a1-nf-sync", "bin/nf-sync.sh", "$HOME/nf-env/bin/nf-sync.sh", True),
                  install_stage("a2-nf-area", "bin/nf-area.sh", "$HOME/nf-env/bin/nf-area.sh", True),
                  install_stage("a3-nf-unit", "bin/nf-unit.sh", "$HOME/nf-env/bin/nf-unit.sh", True),
                  install_stage("a4-nf-stage", "bin/nf-stage.sh", "$HOME/nf-env/bin/nf-stage.sh", True),
                  install_stage("a5-nf-jenkins", "bin/nf-jenkins.sh", "$HOME/nf-env/bin/nf-jenkins.sh", True),
                  install_stage("a6-nf-jenkins-wait", "bin/nf-jenkins-wait.sh", "$HOME/nf-env/bin/nf-jenkins-wait.sh", True),
                  install_stage("a7-assemble-manifest", "bin/assemble-manifest.sh", "$HOME/nf-env/bin/assemble-manifest.sh", True),
                  install_stage("a8-template-xml", "jenkins/nova-fox-e2e-template.config.xml", "$HOME/nf-env/jenkins/nova-fox-e2e-template.config.xml"),
                  ("a9-syntax", "for f in $HOME/nf-env/bin/nf-sync.sh $HOME/nf-env/bin/nf-area.sh $HOME/nf-env/bin/nf-unit.sh $HOME/nf-env/bin/nf-stage.sh $HOME/nf-env/bin/nf-jenkins.sh $HOME/nf-env/bin/nf-jenkins-wait.sh $HOME/nf-env/bin/assemble-manifest.sh; do bash -n $f || exit 1; done && ls -la $HOME/nf-env/bin $HOME/nf-env/jenkins && echo SCAFFOLD-OK"),
              ]),
    "B": dict(title="nf-env B: clone-of-record sync check",
              ram=1, stages=[
                  ("b1-sync", "$HOME/nf-env/bin/nf-sync.sh"),
              ]),
    "C": dict(title="nf-env C: isolated area verify1 + unit suite",
              ram=4, stages=[
                  ("c1-area", "$HOME/nf-env/bin/nf-area.sh create verify1"),
                  ("c2-unit", "$HOME/nf-env/bin/nf-unit.sh verify1"),
              ]),
    "F": dict(title="nf-env F: staging dry check (probe round-trip, ships nothing)",
              ram=1, stages=[
                  ("f1-stage-check", "$HOME/nf-env/bin/nf-stage.sh --check > $HOME/nf-env/registry/stage-check.log 2>&1; rc=$?; cat $HOME/nf-env/registry/stage-check.log; exit $rc"),
              ]),
    "D": dict(title="nf-env D: jenkins template install + one-shot verify run (demo26 smoke)",
              ram=2, stages=[
                  ("d1-install-template", "sudo mkdir -p /var/lib/jenkins/jobs/nova-fox-e2e-template && sudo cp $HOME/nf-env/jenkins/nova-fox-e2e-template.config.xml /var/lib/jenkins/jobs/nova-fox-e2e-template/config.xml && sudo chown -R jenkins:jenkins /var/lib/jenkins/jobs/nova-fox-e2e-template && ls -la /var/lib/jenkins/jobs/nova-fox-e2e-template/"),
                  ("d2-oneshot-run", "$HOME/nf-env/bin/nf-jenkins.sh run demo26 smoke any"),
              ]),
    "E": dict(title="nf-env E: collect jenkins verify build result",
              ram=1, stages=[
                  ("e1-wait", "$HOME/nf-env/bin/nf-jenkins-wait.sh demo26"),
              ]),
    "H": dict(title="nf-env H: refresh unit result summary line (nf-unit grep fix)",
              ram=4, stages=[
                  install_stage("h1-nf-unit-fix", "bin/nf-unit.sh", "$HOME/nf-env/bin/nf-unit.sh", True),
                  ("h2-unit-rerun", "$HOME/nf-env/bin/nf-unit.sh verify1"),
              ]),
    "I": dict(title="nf-env I: jenkins-user git safe.directory for clone of record",
              ram=1, stages=[
                  ("i1-safe-directory", "sudo -u jenkins git config --global --add safe.directory /home/wbic16/nf-repo && sudo -u jenkins git -C /home/wbic16/nf-repo rev-parse HEAD"),
              ]),
    "G": dict(title="nf-env G: assemble manifest + environment status",
              ram=1, stages=[
                  ("g1-manifest", "$HOME/nf-env/bin/assemble-manifest.sh"),
                  ("g2-show", "head -8 $HOME/nf-env/ENVIRONMENT.md"),
              ]),
}

def main():
    which = sys.argv[1]
    job = JOBS[which]
    parts = [f"python3 ~/qexo-dispatch/qexo-dispatch.py submit",
             f'--title "{job["title"]}"',
             "--by emise-qexo-env",
             f"--task {TASK}",
             f"--ram-gb {job['ram']} --bin-gb 32"]
    for name, cmd in job["stages"]:
        assert "'" not in cmd and '"' not in cmd, f"quote in stage {name}"
        parts.append(f"--stage '{name}::{cmd}'")
    remote = " ".join(parts)
    out = os.path.join(HERE, f"submit-{which}.sh")
    with open(out, "w") as f:
        f.write("#!/bin/bash\n")
        f.write(f"{SSH} 'bash -s' <<'REMOTE_EOF'\n")
        f.write(remote + "\n")
        f.write("REMOTE_EOF\n")
    os.chmod(out, 0o755)
    print(f"wrote {out} ({len(remote)} chars remote command)")

if __name__ == "__main__":
    main()
