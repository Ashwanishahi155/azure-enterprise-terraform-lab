# 🚀 Azure Load-Balanced Infrastructure with Terraform

[![Terraform](https://img.shields.io/badge/Terraform-v1.x-623CE4?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure](https://img.shields.io/badge/Azure-azurerm_v4.58-0078D4?logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/)
[![Architecture](https://img.shields.io/badge/Architecture-Modular-success)](#-architecture-overview)

An enterprise-grade, highly available, and secure infrastructure provisioned on **Microsoft Azure** using **Terraform modular design**. This repository deploys a complete load-balanced compute stack with Azure Bastion for secure remote management, custom VNet topologies, network security groups, and extensible modules for Key Vault and SQL Database services.

---

## 📌 Architecture Overview

```mermaid
graph TD
    Client[🌐 Internet / Users] -->|HTTP: Port 80| PublicIP[Public IP: loadbalancer_ip]
    PublicIP --> LB[⚖️ Azure Load Balancer: hrsaheb-lb]
    
    subgraph ResourceGroup [📦 Azure Resource Group: rg-devopsinsiders]
        subgraph VNet [🌐 Virtual Network: vnet-lb 10.0.0.0/16]
            
            subgraph FrontendSubnet [Subnet: frontend-subnet 10.0.1.0/24]
                LB --> Pool[Backend Address Pool]
                Pool --> VM1["💻 VM 1: chinki-vm (Ubuntu 20.04)"]
                Pool --> VM2["💻 VM 2: pinki-vm (Ubuntu 20.04)"]
            end

            subgraph BastionSubnet [Subnet: AzureBastionSubnet 10.0.2.0/24]
                BastionPIP[Public IP: bastion_ip] --> Bastion[🛡️ Azure Bastion: vnet-lb-bastion]
                Bastion -.->|Secure SSH| VM1
                Bastion -.->|Secure SSH| VM2
            end
        end
    end
```

---

## ✨ Features

- 🏗️ **100% Modular Infrastructure**: Clean separation of Terraform modules for high reusability and maintainability.
- ⚖️ **High Availability & Traffic Distribution**: Azure Load Balancer with HTTP Health Probes on Port 80 routing to multi-VM backend pools.
- 🛡️ **Secure Jump Host Access**: Azure Bastion integration eliminating the need for public IP addresses on application VMs.
- 🔒 **Network Isolation & Security**: Custom NSGs (Network Security Groups) attached to dedicated subnet spaces (`frontend-subnet`, `AzureBastionSubnet`).
- 🧩 **Extensible Storage & Secrets**: Includes ready-to-use modules for Azure Key Vault, Secrets management, and Azure SQL Server/Databases.

---

## 📁 Repository Structure

```directory
newlatestl4LB/
├── 📂 modules/                          # Reusable Terraform infrastructure modules
│   ├── 📂 azurerm_bastion/              # Azure Bastion service module
│   ├── 📂 azurerm_key_vault/            # Azure Key Vault module
│   ├── 📂 azurerm_key_vault_secret/     # Key Vault Secret module
│   ├── 📂 azurerm_loadbalancer/         # Azure Load Balancer, Probe, Rules & Pool module
│   ├── 📂 azurerm_nic_lb_association/   # NIC to Load Balancer Backend Pool association
│   ├── 📂 azurerm_public_ip/            # Static / Dynamic Public IP module
│   ├── 📂 azurerm_resource_group/       # Resource Group module
│   ├── 📂 azurerm_sql_database/         # Azure SQL Database module
│   ├── 📂 azurerm_sql_server/           # Azure SQL Server module
│   ├── 📂 azurerm_subnet/               # Subnet creation module
│   ├── 📂 azurerm_virtual_machine/      # Ubuntu VM + NIC + NSG module
│   └── 📂 azurerm_virtual_network/      # VNet creation module
│
├── 📂 todoapp_infra/                    # Environment Root (Main Deployment Stack)
│   ├── 📄 main.tf                       # Module orchestration & configuration
│   ├── 📄 provider.tf                   # Terraform AzureRM provider settings
│   ├── 📄 terraform.tfstate             # State file (Local / Managed)
│   └── 📄 .terraform.lock.hcl           # Provider dependency lock
│
└── 📄 .gitignore                        # Git exclusion rules for secrets/state
```

---

## 🛠️ Prerequisites

Before deploying, ensure you have installed:

1. **[Terraform CLI](https://developer.hashicorp.com/terraform/downloads)** (v1.5.0 or newer)
2. **[Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli)** (`az` command line tool)
3. An active **Microsoft Azure Subscription** with appropriate RBAC permissions (Contributor / Owner).

---

## 🚀 Quick Start & Deployment Guide

### 1️⃣ Authenticate with Azure

```bash
az login
az account set --subscription "YOUR_AZURE_SUBSCRIPTION_ID"
```

### 2️⃣ Navigate to Deployment Directory

```bash
cd todoapp_infra
```

### 3️⃣ Initialize Terraform Workspace

Initialize the provider dependencies and module source paths:

```bash
terraform init
```

### 4️⃣ Review Execution Plan

Inspect the resources that Terraform will create:

```bash
terraform plan
```

### 5️⃣ Provision Infrastructure

Apply the configuration to deploy resources to Azure:

```bash
terraform apply -auto-approve
```

---

## ⚙️ Module Breakdown & Configuration

| Module Name | Description | Key Components |
| :--- | :--- | :--- |
| `azurerm_resource_group` | Manages Azure Resource Group | `rg-devopsinsiders` (Region: `centralindia`) |
| `azurerm_virtual_network` | Main Virtual Network topology | CIDR: `10.0.0.0/16` |
| `azurerm_subnet` | Subnet partitioning | `frontend-subnet` (`10.0.1.0/24`), `AzureBastionSubnet` (`10.0.2.0/24`) |
| `azurerm_public_ip` | Static Public IPs | `loadbalancer_ip`, `bastion_ip` |
| `azurerm_virtual_machine` | Compute Instances | `chinki-vm`, `pinki-vm` (Ubuntu 20.04 LTS, `Standard_B2s`) |
| `azurerm_loadbalancer` | Public Load Balancer & Traffic Rules | `hrsaheb-lb`, Health Probe (TCP/80), `NetflixRule` |
| `azurerm_nic_lb_association` | Backend Pool Binding | Links VM Network Interfaces to `lb-BackEndAddressPool1` |
| `azurerm_bastion` | Managed SSH Jump Host | `vnet-lb-bastion` for zero-public-IP VM management |
| `azurerm_key_vault` / `azurerm_sql_*` | Security & Data Tier Modules | Optional modules available for secrets and database provisioning |

---

## 🔐 Security Best Practices Implemented

- 🟢 **Private Management**: Compute VMs (`chinki-vm` & `pinki-vm`) do not require public IP addresses for SSH access; management is securely routed via Azure Bastion.
- 🟢 **Traffic Isolation**: Distinct subnets isolate public ingress (Load Balancer & Bastion) from internal compute workloads.
- 🟢 **State & Secret Protection**: Sensitive provider states (`.tfstate`) and sensitive file types are listed in `.gitignore`.

> 💡 **Recommendation**: For production environments, migrate the local `terraform.tfstate` to an Azure Blob Storage Remote Backend with state locking enabled.

---

## 🧹 Teardown / Cleanup

To avoid ongoing charges on your Azure subscription, destroy all deployed infrastructure when finished:

```bash
cd todoapp_infra
terraform destroy -auto-approve
```

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!  
Feel free to open an issue or submit a Pull Request.

---

Made with ❤️ by DevOps Insiders
