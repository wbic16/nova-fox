#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/close-ee1429
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < hub-recon2.sh > recon2.out 2>&1; echo "exit=$?"; cat recon2.out
