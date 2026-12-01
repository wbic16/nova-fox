import subprocess, re
r = subprocess.run(["sudo", "cat", "/root/ldap-credentials.txt"], capture_output=True, text=True)
print("rc:", r.returncode, "stdout len:", len(r.stdout), "stderr:", r.stderr[:120])
for line in r.stdout.splitlines():
    if "token" in line:
        print("line shape:", re.sub(r'(?<=[=:]).+', '<v>', line))
