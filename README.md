<div align="center">
  <a href="https://nirvanalabs.io">
    <img src="https://nirvanalabs.io/brand-kit/logo/nirvana-logo-color-black-text.svg" alt="Nirvana Labs" width="320" />
  </a>

  [Sign Up](https://nirvanalabs.io/sign-up) · [Docs](https://docs.nirvanalabs.io) · [API](https://docs.nirvanalabs.io/api) · [Examples](https://github.com/nirvana-labs-examples) · [Terraform](https://registry.terraform.io/providers/nirvana-labs/nirvana/latest) · [TypeScript SDK](https://www.npmjs.com/package/@nirvana-labs/nirvana) · [Go SDK](https://github.com/Nirvana-Labs/nirvana-go) · [CLI](https://github.com/nirvana-labs/nirvana-cli) · [MCP](https://www.npmjs.com/package/@nirvana-labs/nirvana-mcp)
</div>

---

# MongoDB Replica Set on Nirvana Labs

Terraform & Ansible example for deploying a 3-node MongoDB replica set with ABS-backed volumes on Nirvana Labs.

## Architecture

```
+-----------------------------------------------------------------------+
|                       Nirvana VPC (10.x.x.x/24)                       |
|                                                                       |
|  +------------------+  +------------------+  +------------------+     |
|  |    MongoDB #1    |  |    MongoDB #2    |  |    MongoDB #3    |     |
|  |    (Primary)     |  |   (Secondary)    |  |   (Secondary)    |     |
|  |                  |  |                  |  |                  |     |
|  |  +------------+  |  |  +------------+  |  |  +------------+  |     |
|  |  |  Boot Vol  |  |  |  |  Boot Vol  |  |  |  |  Boot Vol  |  |     |
|  |  |   128 GB   |  |  |  |   128 GB   |  |  |  |   128 GB   |  |     |
|  |  |   (ABS)    |  |  |  |   (ABS)    |  |  |  |   (ABS)    |  |     |
|  |  +------------+  |  |  +------------+  |  |  +------------+  |     |
|  +--------+---------+  +--------+---------+  +--------+---------+     |
|           |                     |                     |               |
|           +---------------------+---------------------+               |
|                                 |                                     |
|                        Replica Set: rs0                               |
|                          Port: 27017                                  |
|                                                                       |
+-----------------------------------------------------------------------+
```

## How It Works

1. **Terraform** provisions 3 VMs with separate ABS data volumes
2. **Ansible** installs MongoDB and mounts data volumes
3. **Replica Set** is initialized with automatic primary election
4. **Data** is replicated across all 3 nodes for high availability

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html) >= 2.9
- [Nirvana Labs API Key](https://console.nirvanalabs.io)
- SSH key pair

## Quick Start

### 1. Configure Terraform

```bash
cd terraform

cat > terraform.tfvars << EOF
project_id     = "your-project-id"
ssh_public_key = "ssh-ed25519 AAAA... user@host"
EOF

export NIRVANA_LABS_API_KEY="your-api-key"
```

### 2. Deploy Infrastructure

```bash
terraform init
terraform apply
```

### 3. Generate Ansible Inventory

```bash
cd ..
chmod +x scripts/generate-inventory.sh
./scripts/generate-inventory.sh
```

### 4. Run Ansible Playbook

```bash
cd ansible

# Optional: Set custom credentials (defaults: admin/admin123)
export MONGODB_ADMIN_USER="admin"
export MONGODB_ADMIN_PASS="your-secure-password"

ansible-playbook playbook.yml
```

### 5. Connect to MongoDB

```bash
# Using mongosh
mongosh "mongodb://<NODE1_IP>:27017,<NODE2_IP>:27017,<NODE3_IP>:27017/?replicaSet=rs0"

# With authentication
mongosh "mongodb://admin:admin123@<NODE1_IP>:27017,<NODE2_IP>:27017,<NODE3_IP>:27017/?replicaSet=rs0&authSource=admin"
```

## Configuration

### Terraform Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `instance_type` | `n1-standard-2` | VM instance type |
| `boot_volume_size` | `128` | Boot volume size in GB (includes data) |
| `vm_name_prefix` | `mongodb` | Prefix for VM names |

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `MONGODB_ADMIN_USER` | `admin` | Admin username |
| `MONGODB_ADMIN_PASS` | `admin123` | Admin password |

## What Gets Deployed

| Resource | Count | Description |
|----------|-------|-------------|
| VPC | 1 | Private network for MongoDB cluster |
| VMs | 3 | Ubuntu 24.04 with MongoDB 8.0 (128GB ABS boot volumes) |
| Firewall Rules | 3 | SSH, MongoDB internal, MongoDB external |

## Ports

| Port | Protocol | Service |
|------|----------|---------|
| 22 | TCP | SSH |
| 27017 | TCP | MongoDB |

## Replica Set Operations

### Check Replica Set Status

```javascript
rs.status()
```

### View Current Primary

```javascript
rs.isMaster().primary
```

### Force Reconfiguration

```javascript
rs.reconfig(rs.conf(), {force: true})
```

### Step Down Primary

```javascript
rs.stepDown()
```

## Backup & Restore

### Create Backup

```bash
mongodump --uri="mongodb://admin:password@<PRIMARY_IP>:27017/?replicaSet=rs0&authSource=admin" --out=/backup/$(date +%Y%m%d)
```

### Restore Backup

```bash
mongorestore --uri="mongodb://admin:password@<PRIMARY_IP>:27017/?replicaSet=rs0&authSource=admin" /backup/20240101
```

## Cleanup

```bash
cd terraform
terraform destroy
```

## Security Notes

- Change default admin credentials in production
- Consider restricting MongoDB port to VPC-only access
- Enable authentication for all connections
- Use TLS for production deployments
- Regular backups are recommended

## Resources

- [MongoDB Replica Set Documentation](https://www.mongodb.com/docs/manual/replication/)
- [MongoDB Security Checklist](https://www.mongodb.com/docs/manual/administration/security-checklist/)
- [Nirvana Labs Documentation](https://docs.nirvanalabs.io)

## License

Apache 2.0 — see [LICENSE](LICENSE.md).
