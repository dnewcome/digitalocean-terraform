#!/bin/bash
set -e

export TF_VAR_do_token=$(grep TF_VAR_DO_TOKEN .env | tail -1 | cut -d= -f2)

case "$1" in
  up)
    terraform apply -auto-approve
    IP=$(terraform output -raw droplet_ip)
    echo "Waiting for server to be ready..."
    for i in $(seq 1 24); do
      if curl -s --max-time 5 "http://$IP:3000" > /dev/null 2>&1; then
        echo "Ready! http://$IP:3000"
        exit 0
      fi
      sleep 10
    done
    echo "Timed out waiting for server. Check /var/log/cloud-init-output.log on the droplet."
    exit 1
    ;;
  down)
    terraform destroy -auto-approve
    ;;
  *)
    echo "Usage: $0 [up|down]"
    exit 1
    ;;
esac
