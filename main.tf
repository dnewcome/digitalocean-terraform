terraform {
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
  }
}

provider "digitalocean" {
  token = var.do_token
}

resource "digitalocean_firewall" "hello_world" {
  name = "hello-world"

  droplet_ids = [digitalocean_droplet.hello_world.id]

  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  inbound_rule {
    protocol         = "tcp"
    port_range       = "3000"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "tcp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "udp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
}

resource "digitalocean_droplet" "hello_world" {
  name      = "hello-world"
  region    = "nyc3"
  size      = "s-1vcpu-1gb"
  image     = "ubuntu-22-04-x64"
  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y nodejs npm
    mkdir -p /app
    cat > /app/server.js <<'JS'
    const http = require('http');
    const server = http.createServer((req, res) => {
      res.writeHead(200, { 'Content-Type': 'text/plain' });
      res.end('Hello World from DigitalOcean!\n');
    });
    server.listen(3000, () => console.log('Listening on port 3000'));
    JS
    node /app/server.js &
  EOF
}

output "droplet_ip" {
  value = digitalocean_droplet.hello_world.ipv4_address
}

output "hello_world_url" {
  value = "http://${digitalocean_droplet.hello_world.ipv4_address}:3000"
}
