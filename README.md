# Ansible Homework #5 - Grafana + Loki Logging Stack

Centralized logging infrastructure using Loki and Promtail, deployed with Terraform and Ansible, with GitLab CI/CD integration.

## 🎯 Homework #5 Requirements

✅ **Set up Grafana + Loki based on lecture material**  
✅ **Integrate log exporter (Promtail) deployment in GitLab CI/CD**  
✅ **Provide Grafana links in README**

---

## 📊 Monitoring URLs

| Service | URL | Credentials |
|---------|-----|-------------|
| **Grafana** | http://84.201.132.42:3000 | admin / homework5admin |
| **Loki** | http://84.201.132.42:3100 | - |

---

## 🏗️ Architecture
```
┌─────────────────────────────────────────────────────────────┐
│                    Monitoring Server                         │
│  ┌─────────────────┐      ┌─────────────────┐              │
│  │      Loki       │◀─────│    Grafana      │              │
│  │     :3100       │      │     :3000       │              │
│  └────────▲────────┘      └─────────────────┘              │
│           │ receives logs                                    │
└───────────┼─────────────────────────────────────────────────┘
            │
            │ push logs
            │
┌───────────┴─────────────────────────────────────────────────┐
│                    Target Servers                            │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐   │
│  │ GitLab Runner │  │  App Staging  │  │App Production │   │
│  │   Promtail    │  │   Promtail    │  │   Promtail    │   │
│  │  (log agent)  │  │  (log agent)  │  │  (log agent)  │   │
│  └───────────────┘  └───────────────┘  └───────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

---

## 📁 Project Structure
```
homework_2/
├── terraform/                    # Yandex Cloud infrastructure
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
│
├── roles/
│   ├── loki/                    # Loki log aggregator
│   ├── promtail/                # Promtail log collector
│   ├── grafana/                 # Grafana dashboards
│   └── node_exporter/           # Node metrics (optional)
│
├── playbooks/
│   ├── site.yml                 # Full deployment
│   ├── loki-stack.yml           # Loki + Grafana
│   ├── promtail.yml             # Promtail only
│   └── fix-repos.yml            # Fix apt repositories
│
├── inventories/staging/
│   ├── hosts.ini
│   └── group_vars/all.yml
│
├── .gitlab-ci.yml               # CI/CD pipeline
└── README.md
```

---

## 🚀 Quick Start

### 1. Create Infrastructure (Terraform)
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your Yandex Cloud credentials
terraform init
terraform apply
```

### 2. Update Ansible Inventory

Update `inventories/staging/hosts.ini` and `inventories/staging/group_vars/all.yml` with IPs from Terraform output.

### 3. Deploy Logging Stack
```bash
# Fix repositories (Debian)
ansible-playbook -i inventories/staging/hosts.ini playbooks/fix-repos.yml

# Deploy Loki + Grafana
ansible-playbook -i inventories/staging/hosts.ini playbooks/loki-stack.yml

# Deploy Promtail to all servers
ansible-playbook -i inventories/staging/hosts.ini playbooks/promtail.yml
```

---

## 🔍 Using Grafana to View Logs

1. Open Grafana: **http://84.201.132.42:3000**
2. Login: `admin` / `homework5admin`
3. Go to **Explore** (compass icon)
4. Select **Loki** datasource
5. Try these queries:
```logql
# All syslog messages
{job="syslog"}

# Logs from specific host
{host="app-production"}

# Auth logs (SSH, sudo)
{job="authlog"}

# Filter by content
{job="syslog"} |= "error"

# All logs from all hosts
{job=~".+"}
```

---

## 🔧 GitLab CI/CD Setup

### CI/CD Variables (GitLab → Settings → CI/CD → Variables)

| Variable | Value |
|----------|-------|
| `SSH_PRIVATE_KEY` | Your SSH private key |

### Pipeline Jobs

| Job | Description | Trigger |
|-----|-------------|---------|
| `validate:ansible` | Syntax check playbooks | Auto |
| `lint:yaml` | YAML linting | Auto |
| `deploy:loki-stack` | Deploy Loki + Grafana | Manual |
| `deploy:promtail` | Deploy Promtail agents | Manual |
| `deploy:full` | Full deployment | Manual |

---

## 🖥️ Servers

| Server | Public IP | Internal IP | Role |
|--------|-----------|-------------|------|
| monitoring-server | 84.201.132.42 | 10.10.10.21 | Loki + Grafana |
| gitlab-runner | 89.169.155.235 | 10.10.10.30 | Promtail |
| app-staging | 89.169.142.37 | 10.10.10.25 | Promtail |
| app-production | 62.84.117.77 | 10.10.10.24 | Promtail |

---

## 📊 Log Sources Collected

Promtail collects these logs from each server:

| Log Path | Job Label | Description |
|----------|-----------|-------------|
| `/var/log/syslog` | syslog | System messages |
| `/var/log/auth.log` | authlog | Authentication logs |
| `/var/log/*.log` | varlogs | All other logs |

---

## 🧪 Testing
```bash
# Test connectivity
ansible -i inventories/staging/hosts.ini all -m ping

# Check Loki health
curl http://84.201.132.42:3100/ready

# Check Grafana health
curl http://84.201.132.42:3000/api/health

# List hosts sending logs
curl -s "http://84.201.132.42:3100/loki/api/v1/label/host/values"

# Check Promtail status on servers
ansible -i inventories/staging/hosts.ini promtail -m shell -a "curl -s http://localhost:9080/ready"
```

---

## 🗑️ Cleanup
```bash
cd terraform
terraform destroy -auto-approve
```

---

## 📚 References

- [Grafana Loki Documentation](https://grafana.com/docs/loki/latest/)
- [Promtail Configuration](https://grafana.com/docs/loki/latest/clients/promtail/)
- [LogQL Query Language](https://grafana.com/docs/loki/latest/logql/)

---

## 🏆 Author

Created for OTUS DevOps Course - Ansible Homework #5
