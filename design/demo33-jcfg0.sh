#!/bin/bash
sudo sed 's/[A-Za-z0-9_+/=-]\{8,\}/***/g' /root/ldap-credentials.txt | head -30
