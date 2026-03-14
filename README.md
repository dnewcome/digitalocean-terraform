# DigitalOcean Terraform Template

A minimal Terraform template for deploying a Node.js app to a DigitalOcean Droplet. Use this repo as a starting point for new projects.

## What's included

| File | Purpose |
|------|---------|
| `main.tf` | Droplet + firewall resources and outputs |
| `variables.tf` | Declares the DO API token variable |
| `tf.sh` | Helper script for one-command deploy/destroy |
| `.env` | Holds your DO API token (never commit this) |
| `.claude/commands/do-deploy.md` | Claude Code skill for adapting this template to new projects |

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) installed
- A DigitalOcean account with a full-access API token

### Getting a DigitalOcean API token

1. Go to https://cloud.digitalocean.com/account/api/tokens
2. Click **Generate New Token**
3. Give it a name, select **Full Access**, set an expiry
4. Copy the token — it's only shown once

## Setup

Create a `.env` file in the project root:

```
TF_VAR_DO_TOKEN=dop_v1_your_token_here
```

Then initialize Terraform:

```bash
terraform init
```

## Usage

### Deploy

```bash
./tf.sh up
```

This will:
1. Run `terraform apply` to create the Droplet and Firewall
2. Poll port 3000 every 10 seconds until the server responds (up to 4 minutes)
3. Print the URL when ready

### Destroy

```bash
./tf.sh down
```

Tears down all resources. Always run this when done to avoid charges.

## What gets deployed

- **Droplet**: Ubuntu 22.04, `s-1vcpu-1gb` (~$6/mo), region `nyc3`
- **Firewall**: inbound on port 22 (SSH) and 3000 (app), full outbound
- **App**: a Node.js HTTP server started via `user_data` cloud-init on first boot

The server responds to all requests with:

```
Hello World from DigitalOcean!
```

## Outputs

After `terraform apply`, two values are printed:

| Output | Example |
|--------|---------|
| `droplet_ip` | `167.71.240.93` |
| `hello_world_url` | `http://167.71.240.93:3000` |

You can retrieve them anytime with:

```bash
terraform output
```

## Customizing for a new project

Use the included Claude Code skill to adapt this template for a different app:

```
/do-deploy
```

Claude will ask about your app's port, start command, dependencies, region, and droplet size, then rewrite the Terraform files accordingly. See [`.claude/commands/do-deploy.md`](.claude/commands/do-deploy.md) for full details.

## Troubleshooting

**Server not responding after deploy**
Cloud-init takes ~2 minutes. `tf.sh up` polls automatically, but if it times out, SSH into the droplet and check:
```bash
cat /var/log/cloud-init-output.log
```

**Firewall 403 error**
Your API token doesn't have write access to firewalls. Regenerate it with **Full Access** at https://cloud.digitalocean.com/account/api/tokens.

**State out of sync after manually deleting a resource in the UI**
Run `terraform destroy` to clean up the remaining resources and reset state. Terraform will gracefully handle resources that no longer exist.

## .gitignore recommendations

```
.env
.terraform/
terraform.tfstate
terraform.tfstate.backup
```
