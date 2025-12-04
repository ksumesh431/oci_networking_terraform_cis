# 🌐 OCI CIS-Compliant Network Infrastructure

Enterprise-grade, CIS-compliant Oracle Cloud Infrastructure (OCI) networking using the **official OCI Landing Zones Networking Module**.

## 📋 Overview

This project provisions a complete network infrastructure in Oracle Cloud Infrastructure using the [**OCI Landing Zones Networking Module**](https://github.com/oci-landing-zones/terraform-oci-modules-networking) — Oracle's official, CIS-compliant Terraform module. The entire network topology is defined declaratively in `terraform.tfvars`.

## 💡 Key Principle: Single Source of Truth

> **All configuration is centralized in `terraform.tfvars`**

The `terraform.tfvars` file serves as the **single source of truth** for your entire network topology. The OCI Landing Zone module reads this configuration and provisions all resources automatically.

| Benefit | Description |
|---------|-------------|
| **Simplicity** | One file to review and modify for any configuration changes |
| **CIS Compliance** | Built-in validation prevents common security misconfigurations |
| **Declarative** | Define WHAT you want, the module handles HOW |
| **Consistency** | Same structure across all environments |

## 📁 Project Structure

```text
poc-oci-network/
│
├── envs/                              # Environment-specific configurations
│   └── test/
│       ├── terraform.tfvars           # ⭐ SINGLE SOURCE OF TRUTH
│       ├── main.tf                    # Module invocation (Landing Zone module)
│       ├── variables.tf               # Variable declarations
│       ├── outputs.tf                 # Output definitions
│       └── providers.tf               # Provider & backend configuration
│
├── README.md                          # This documentation
└── .gitignore                         # Git exclusions
```

## 🔧 Remote Module Used

This project uses the official **OCI Landing Zones Networking Module**:

```hcl
module "oci_lz_network" {
  source = "github.com/oci-landing-zones/terraform-oci-modules-networking?ref=v0.7.8"
  
  network_configuration = var.network_configuration
}
```

| Property | Value |
|----------|-------|
| **Source** | [oci-landing-zones/terraform-oci-modules-networking](https://github.com/oci-landing-zones/terraform-oci-modules-networking) |
| **Version** | v0.7.8 |
| **License** | Universal Permissive License v1.0 |
| **CIS Compliance** | ✅ Built-in validation |

## 🛡️ CIS Compliance Features

The OCI Landing Zone module includes built-in CIS compliance checks (`default_enable_cis_checks = true`):

| Check | Description |
|-------|-------------|
| **SSH (Port 22)** | Blocks `0.0.0.0/0` ingress on SSH |
| **RDP (Port 3389)** | Blocks `0.0.0.0/0` ingress on RDP |
| **Security Best Practices** | Validates security rule configurations |

## 🏗️ Resources Created

The `terraform.tfvars` configuration provisions:

### 🌐 Network Foundation

| Resource | Description |
|----------|-------------|
| **VCN** | Virtual Cloud Network (10.247.0.0/26) |
| **Internet Gateway** | Public internet access |
| **NAT Gateway** | Private subnet outbound access |
| **Service Gateway** | Access to OCI services without traversing internet |
| **DHCP Options** | Default DNS configuration |

### 🔌 Subnets

| Subnet | CIDR Block | Type | Purpose |
|--------|------------|------|---------|
| `PUBLIC-LB-SUBNET` | 10.247.0.0/28 | Public | Load Balancers |
| `PRIVATE-APP-SUBNET` | 10.247.0.16/28 | Private | Application Tier |
| `PRIVATE-DB-SUBNET` | 10.247.0.32/28 | Private | Database Tier |

### 🔒 Network Security Groups

| NSG | Purpose |
|-----|---------|
| **LB-NSG** | Load Balancer tier (HTTP/HTTPS from internet) |
| **APP-NSG** | Application tier (traffic from LB, SSH from VCN) |
| **DB-NSG** | Database tier (Oracle DB ports from App tier) |

### 🗺️ Routing

| Route Table | Associated Subnets | Routes |
|-------------|-------------------|--------|
| `PUBLIC-ROUTE-TABLE` | PUBLIC-LB-SUBNET | → Internet Gateway |
| `PRIVATE-ROUTE-TABLE` | PRIVATE-APP, PRIVATE-DB | → NAT Gateway, Service Gateway |

## 🏛️ Architecture

```text
                                INTERNET
                                   |
                                   | (Ingress)
                                   v
+-----------------------------------------------------------------------+
|  VCN: test-vcn (10.247.0.0/26)                                        |
|                                                                       |
|    +------------------+                                               |
|    | Internet Gateway |                                               |
|    +---------+--------+                                               |
|              |                                                        |
|    +---------v--------------+          +--------------------------+   |
|    | PUBLIC-LB-SUBNET       |          | NSG: LB-NSG              |   |
|    | 10.247.0.0/28          |<---------| Ingress: TCP 80, 443     |   |
|    +---------+--------------+          +--------------------------+   |
|              |                                                        |
|              v                                                        |
|    +------------------------+          +--------------------------+   |
|    | PRIVATE-APP-SUBNET     |--------->| NAT Gateway              |---+--> INTERNET (Egress)
|    | 10.247.0.16/28         |          +--------------------------+   |
|    |                        |                                         |
|    |                        |          +--------------------------+   |
|    | NSG: APP-NSG           |--------->| Service Gateway          |---+--> OCI SERVICES
|    +---------+--------------+          +--------------------------+   |
|              |                                                        |
|              v                                                        |
|    +------------------------+          +--------------------------+   |
|    | PRIVATE-DB-SUBNET      |          | NSG: DB-NSG              |   |
|    | 10.247.0.32/28         |<---------| Ingress: Oracle DB Port  |   |
|    +------------------------+          +--------------------------+   |
|                                                                       |
+-----------------------------------------------------------------------+
```


All network changes are made in `terraform.tfvars`. The configuration structure follows the OCI Landing Zone module schema:

```hcl
network_configuration = {
  default_compartment_id    = "ocid1.compartment.oc1..xxx"
  default_enable_cis_checks = true  # 🛡️ CIS compliance

  network_configuration_categories = {
    test = {
      vcns = {
        TEST-VCN = {
          # VCN configuration
          subnets              = { ... }
          route_tables         = { ... }
          security_lists       = { ... }
          network_security_groups = { ... }
          vcn_specific_gateways   = { ... }
        }
      }
    }
  }
}
```

### Adding New Environments

```bash
# 1. Copy existing environment
cp -r envs/test envs/prod

# 2. Update terraform.tfvars with production values
cd envs/prod
vim terraform.tfvars

# 3. Initialize and apply
terraform init
terraform apply
```

## 📝 Common Commands

| Command | Purpose |
|---------|---------|
| `terraform fmt -recursive` | Format all configuration files |
| `terraform validate` | Validate syntax |
| `terraform plan` | Preview changes |
| `terraform apply` | Apply changes |
| `terraform output` | View created resources |
| `terraform destroy` | Destroy infrastructure |

## 📚 References

| Resource | Link |
|----------|------|
| 📦 OCI Landing Zone Networking Module | [GitHub Repository](https://github.com/oci-landing-zones/terraform-oci-modules-networking) |
| 📖 Module Documentation | [Module README](https://github.com/oci-landing-zones/terraform-oci-modules-networking#readme) |
| 🔖 Module Releases | [GitHub Releases](https://github.com/oci-landing-zones/terraform-oci-modules-networking/releases) |
| 📖 OCI Networking Docs | [Oracle Documentation](https://docs.oracle.com/en-us/iaas/Content/Network/Concepts/overview.htm) |
| 🔐 CIS OCI Benchmark | [CIS Website](https://www.cisecurity.org/benchmark/oracle_cloud) |

