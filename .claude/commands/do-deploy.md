Set up and manage a DigitalOcean Terraform deployment for this project.

## What this skill does

Helps you create or manage a Terraform-based DigitalOcean deployment with:
- A Droplet running Ubuntu 22.04
- A Firewall with configurable open ports
- A `user_data` bootstrap script to install dependencies and start your app
- A `tf.sh` helper script for easy `up`/`down` commands
- A `.env` file for the DO API token

## Steps

1. **Check for existing files** — look for `main.tf`, `variables.tf`, `tf.sh`, and `.env` in the current directory.

2. **Check for a `.env` file** with a `TF_VAR_DO_TOKEN` entry. If missing, ask the user for their DigitalOcean API token (full access) and write it to `.env`. Remind them the token can be created at https://cloud.digitalocean.com/account/api/tokens.

3. **Determine the app details** — ask the user:
   - What port does their app listen on? (default: 3000)
   - What command starts their app? (e.g. `node server.js`, `npm start`)
   - What dependencies need to be installed via apt? (default: `nodejs npm`)
   - What region? (default: `nyc3`)
   - What droplet size? (default: `s-1vcpu-1gb` = $6/mo)

4. **Write or update `main.tf`** using the pattern from this repo:
   - `digitalocean_droplet` resource with `user_data` bootstrap script
   - `digitalocean_firewall` resource open on port 22 (SSH) and the app port
   - Outputs for `droplet_ip` and the app URL

5. **Write or update `variables.tf`** with the `do_token` variable.

6. **Write or update `tf.sh`** using the pattern from this repo:
   - `./tf.sh up` — runs `terraform apply`, polls the app port until ready, prints the URL
   - `./tf.sh down` — runs `terraform destroy`
   - Reads the token from `.env` automatically

7. **Run `terraform init`** if `.terraform/` doesn't exist yet.

8. **Ask the user** if they want to deploy now (`./tf.sh up`) or just review the files first.

## Key patterns from this repo

**Token handling in tf.sh:**
```bash
export TF_VAR_do_token=$(grep TF_VAR_DO_TOKEN .env | tail -1 | cut -d= -f2)
```

**Polling loop in tf.sh up:**
```bash
for i in $(seq 1 24); do
  if curl -s --max-time 5 "http://$IP:PORT" > /dev/null 2>&1; then
    echo "Ready! http://$IP:PORT"
    exit 0
  fi
  sleep 10
done
```

**user_data bootstrap pattern:**
```hcl
user_data = <<-EOF
  #!/bin/bash
  apt-get update -y
  apt-get install -y nodejs npm
  mkdir -p /app
  cat > /app/server.js <<'JS'
  // app code here
  JS
  node /app/server.js &
EOF
```

**Firewall pattern** — always include SSH (22) plus the app port. Full outbound access.

## Notes
- `user_data` runs once on first boot; cloud-init takes ~2 minutes (mostly `apt-get install`)
- Always destroy with `./tf.sh down` when done to avoid charges
- Never commit `.env` to git — add it to `.gitignore`
- The DO token env var is uppercase in `.env` (`TF_VAR_DO_TOKEN`) but must be lowercased for Terraform (`TF_VAR_do_token`)
