# ==============================================================================
# ⭐ SINGLE SOURCE OF TRUTH - terraform.tfvars
# ==============================================================================
# This file contains ALL configuration for your OCI network infrastructure.
# The OCI Landing Zone Networking module reads this configuration and creates
# all resources automatically with CIS compliance validation.
#
# Documentation: https://github.com/oci-landing-zones/terraform-oci-modules-networking
# ==============================================================================

# ------------------------------------------------------------------------------
# 🔐 OCI PROVIDER AUTHENTICATION
# ------------------------------------------------------------------------------
# Get these values from your OCI Console:
# - tenancy_ocid: Profile Menu → Tenancy: <your-tenancy-name>
# - user_ocid: Profile Menu → My Profile → OCID
# - fingerprint: Profile Menu → My Profile → API Keys → Fingerprint
# - private_key_path: Path to your downloaded API private key
# - region: e.g., us-ashburn-1, eu-frankfurt-1, ap-mumbai-1
# ------------------------------------------------------------------------------

tenancy_ocid     = "ocid1.tenancy.oc1.."
user_ocid        = "ocid1.user.oc1.."
fingerprint      = "0e:af:"
private_key_path = "~/.oci/oci_api_key.pem"
region           = "us-ashburn-1"

# Optional: Home region for IAM operations (usually same as region)
# home_region = "us-ashburn-1"

# ==============================================================================
# 🌐 NETWORK CONFIGURATION
# ==============================================================================
# This is the main configuration block that defines your entire network topology.
# The module creates all resources based on this configuration.
#
# CIS Compliance is ENABLED by default (default_enable_cis_checks = true)
# The module will validate that:
# - No 0.0.0.0/0 ingress allowed on SSH (port 22)
# - No 0.0.0.0/0 ingress allowed on RDP (port 3389)
# ==============================================================================

network_configuration = {

  # ----------------------------------------------------------------------------
  # Global Defaults (applied to all resources unless overridden)
  # ----------------------------------------------------------------------------
  default_compartment_id    = "ocid1.compartment.oc1..aaaaaaaatwkkm4yefqdowqdvais2wjybtsb3nt7lmzgwafv4xwbhgsmhoplq" # Existing compartment named "poc-network"
  default_enable_cis_checks = true                                                                                  # 🛡️ Enable CIS compliance validation
  default_freeform_tags = {
    "Environment" = "test"
    "Project"     = "poc-oci-network"
    "ManagedBy"   = "terraform"
  }

  # ----------------------------------------------------------------------------
  # Network Configuration Categories
  # ----------------------------------------------------------------------------
  # Categories group resources logically. You can have multiple categories
  # for different environments (production, test) or business units.
  # ----------------------------------------------------------------------------
  network_configuration_categories = {

    # ==========================================================================
    # TEST ENVIRONMENT CATEGORY
    # ==========================================================================
    test = {

      # Optional: Override compartment for this category
      # category_compartment_id = "ocid1.compartment.oc1..different-compartment"

      # ========================================================================
      # VCNs (Virtual Cloud Networks)
      # ========================================================================
      vcns = {

        # ----------------------------------------------------------------------
        # TEST-VCN: Main VCN for test environment
        # ----------------------------------------------------------------------
        TEST-VCN = {
          display_name                     = "test-vcn"
          cidr_blocks                      = ["10.247.0.0/26"]
          dns_label                        = "testvcn"
          is_ipv6enabled                   = false
          is_oracle_gua_allocation_enabled = false
          block_nat_traffic                = false

          # --------------------------------------------------------------------
          # SUBNETS
          # --------------------------------------------------------------------
          # CIS Best Practices:
          # - Use private subnets (prohibit_public_ip_on_vnic = true)
          # - Assign NSGs to subnets
          # - Use specific route tables per subnet tier
          # --------------------------------------------------------------------
          subnets = {

            # Public Load Balancer Subnet (only public subnet)
            # VCN: 10.247.0.0/26 = 64 IPs (10.247.0.0 - 10.247.0.63)
            # Subnet layout: 3x /28 subnets (16 IPs each)
            PUBLIC-LB-SUBNET = {
              cidr_block                 = "10.247.0.0/28" # 10.247.0.0 - 10.247.0.15
              display_name               = "test-public-lb-subnet"
              dns_label                  = "publb"
              prohibit_internet_ingress  = false # Allow internet ingress for LB
              prohibit_public_ip_on_vnic = false # Allow public IPs for LB
              dhcp_options_key           = "default_dhcp_options"
              route_table_key            = "PUBLIC-ROUTE-TABLE"
              security_list_keys         = ["PUBLIC-LB-SECURITY-LIST"]
            }

            # Private Web/App Tier Subnet
            PRIVATE-APP-SUBNET = {
              cidr_block                 = "10.247.0.16/28" # 10.247.0.16 - 10.247.0.31
              display_name               = "test-private-app-subnet"
              dns_label                  = "privapp"
              prohibit_internet_ingress  = true # 🛡️ CIS: Block internet ingress
              prohibit_public_ip_on_vnic = true # 🛡️ CIS: No public IPs
              dhcp_options_key           = "default_dhcp_options"
              route_table_key            = "PRIVATE-ROUTE-TABLE"
              security_list_keys         = ["PRIVATE-SECURITY-LIST"]
            }

            # Private Database Tier Subnet
            PRIVATE-DB-SUBNET = {
              cidr_block                 = "10.247.0.32/28" # 10.247.0.32 - 10.247.0.47
              display_name               = "test-private-db-subnet"
              dns_label                  = "privdb"
              prohibit_internet_ingress  = true # 🛡️ CIS: Block internet ingress
              prohibit_public_ip_on_vnic = true # 🛡️ CIS: No public IPs
              dhcp_options_key           = "default_dhcp_options"
              route_table_key            = "PRIVATE-ROUTE-TABLE"
              security_list_keys         = ["PRIVATE-SECURITY-LIST"]
            }
          }

          # --------------------------------------------------------------------
          # ROUTE TABLES
          # --------------------------------------------------------------------
          route_tables = {

            # Public Route Table (for LB subnet - routes to Internet Gateway)
            PUBLIC-ROUTE-TABLE = {
              display_name = "test-public-rtable"
              route_rules = {
                TO-INTERNET = {
                  description        = "Route to Internet Gateway for public access"
                  destination        = "0.0.0.0/0"
                  destination_type   = "CIDR_BLOCK"
                  network_entity_key = "INTERNET-GATEWAY"
                }
              }
            }

            # Private Route Table (for App/DB subnets - routes via NAT & Service GW)
            PRIVATE-ROUTE-TABLE = {
              display_name = "test-private-rtable"
              route_rules = {
                TO-NAT = {
                  description        = "Route to NAT Gateway for outbound internet access"
                  destination        = "0.0.0.0/0"
                  destination_type   = "CIDR_BLOCK"
                  network_entity_key = "NAT-GATEWAY"
                }
                TO-OSN = {
                  description        = "Route to Service Gateway for OCI services"
                  destination        = "all-services" # All OCI services in region
                  destination_type   = "SERVICE_CIDR_BLOCK"
                  network_entity_key = "SERVICE-GATEWAY"
                }
              }
            }
          }

          # --------------------------------------------------------------------
          # SECURITY LISTS (Basic - use NSGs for granular control)
          # --------------------------------------------------------------------
          # NOTE: Security lists use LIST format for rules (not maps like NSGs)
          # --------------------------------------------------------------------
          security_lists = {

            PUBLIC-LB-SECURITY-LIST = {
              display_name = "test-public-lb-seclist"

              ingress_rules = [
                # Allow HTTPS from anywhere (for Load Balancer)
                {
                  description  = "Allow HTTPS from internet"
                  protocol     = "TCP"
                  stateless    = false
                  src          = "0.0.0.0/0"
                  src_type     = "CIDR_BLOCK"
                  dst_port_min = 443
                  dst_port_max = 443
                },
                # Allow HTTP from anywhere (redirect to HTTPS)
                {
                  description  = "Allow HTTP from internet (for redirect)"
                  protocol     = "TCP"
                  stateless    = false
                  src          = "0.0.0.0/0"
                  src_type     = "CIDR_BLOCK"
                  dst_port_min = 80
                  dst_port_max = 80
                }
              ]

              egress_rules = [
                # Allow egress to App subnet
                {
                  description  = "Allow egress to App subnet"
                  protocol     = "TCP"
                  stateless    = false
                  dst          = "10.247.0.16/28"
                  dst_type     = "CIDR_BLOCK"
                  dst_port_min = 8080
                  dst_port_max = 8080
                }
              ]
            }

            PRIVATE-SECURITY-LIST = {
              display_name = "test-private-seclist"

              ingress_rules = [
                # Allow traffic from within VCN
                {
                  description = "Allow all traffic from VCN CIDR"
                  protocol    = "ALL"
                  stateless   = false
                  src         = "10.247.0.0/26"
                  src_type    = "CIDR_BLOCK"
                }
              ]

              egress_rules = [
                # Allow all egress (controlled by route tables)
                {
                  description = "Allow all egress traffic"
                  protocol    = "ALL"
                  stateless   = false
                  dst         = "0.0.0.0/0"
                  dst_type    = "CIDR_BLOCK"
                }
              ]
            }
          }

          # --------------------------------------------------------------------
          # NETWORK SECURITY GROUPS (NSGs) - Recommended for CIS compliance
          # --------------------------------------------------------------------
          # NSGs provide granular, stateful security at the VNIC level.
          # Use NSGs over Security Lists for better CIS compliance.
          # --------------------------------------------------------------------
          network_security_groups = {

            # Load Balancer NSG
            LB-NSG = {
              display_name = "test-lb-nsg"

              ingress_rules = {
                FROM-INTERNET-HTTPS = {
                  description  = "Allow HTTPS from internet"
                  stateless    = false
                  protocol     = "TCP"
                  src          = "0.0.0.0/0"
                  src_type     = "CIDR_BLOCK"
                  dst_port_min = 443
                  dst_port_max = 443
                }
                FROM-INTERNET-HTTP = {
                  description  = "Allow HTTP from internet (redirect to HTTPS)"
                  stateless    = false
                  protocol     = "TCP"
                  src          = "0.0.0.0/0"
                  src_type     = "CIDR_BLOCK"
                  dst_port_min = 80
                  dst_port_max = 80
                }
              }

              egress_rules = {
                TO-APP-NSG = {
                  description  = "Allow traffic to App tier"
                  stateless    = false
                  protocol     = "TCP"
                  dst          = "APP-NSG"
                  dst_type     = "NETWORK_SECURITY_GROUP"
                  dst_port_min = 8080
                  dst_port_max = 8080
                }
                TO-OSN = {
                  description  = "Allow HTTPS to Oracle Services Network"
                  stateless    = false
                  protocol     = "TCP"
                  dst          = "all-services"
                  dst_type     = "SERVICE_CIDR_BLOCK"
                  dst_port_min = 443
                  dst_port_max = 443
                }
              }
            }

            # Application Tier NSG
            APP-NSG = {
              display_name = "test-app-nsg"

              ingress_rules = {
                FROM-LB-NSG = {
                  description  = "Allow traffic from Load Balancer"
                  stateless    = false
                  protocol     = "TCP"
                  src          = "LB-NSG"
                  src_type     = "NETWORK_SECURITY_GROUP"
                  dst_port_min = 8080
                  dst_port_max = 8080
                }
                # 🛡️ CIS COMPLIANT: SSH only from specific CIDR (NOT 0.0.0.0/0)
                FROM-BASTION-SSH = {
                  description  = "Allow SSH from Bastion/Admin CIDR only"
                  stateless    = false
                  protocol     = "TCP"
                  src          = "10.247.0.0/26" # 🔒 Replace with your bastion/admin CIDR
                  src_type     = "CIDR_BLOCK"
                  dst_port_min = 22
                  dst_port_max = 22
                }
              }

              egress_rules = {
                TO-DB-NSG = {
                  description  = "Allow database connections to DB tier"
                  stateless    = false
                  protocol     = "TCP"
                  dst          = "DB-NSG"
                  dst_type     = "NETWORK_SECURITY_GROUP"
                  dst_port_min = 1521
                  dst_port_max = 1522
                }
                TO-OSN = {
                  description  = "Allow HTTPS to Oracle Services Network"
                  stateless    = false
                  protocol     = "TCP"
                  dst          = "all-services"
                  dst_type     = "SERVICE_CIDR_BLOCK"
                  dst_port_min = 443
                  dst_port_max = 443
                }
              }
            }

            # Database Tier NSG
            DB-NSG = {
              display_name = "test-db-nsg"

              ingress_rules = {
                FROM-APP-NSG = {
                  description  = "Allow database connections from App tier"
                  stateless    = false
                  protocol     = "TCP"
                  src          = "APP-NSG"
                  src_type     = "NETWORK_SECURITY_GROUP"
                  dst_port_min = 1521
                  dst_port_max = 1522
                }
                # 🛡️ CIS COMPLIANT: SSH only from specific CIDR (NOT 0.0.0.0/0)
                FROM-BASTION-SSH = {
                  description  = "Allow SSH from Bastion/Admin CIDR only"
                  stateless    = false
                  protocol     = "TCP"
                  src          = "10.247.0.0/26" # 🔒 VCN CIDR (allow SSH from within VCN)
                  src_type     = "CIDR_BLOCK"
                  dst_port_min = 22
                  dst_port_max = 22
                }
              }

              egress_rules = {
                TO-OSN = {
                  description  = "Allow HTTPS to Oracle Services Network (for DB backups, etc.)"
                  stateless    = false
                  protocol     = "TCP"
                  dst          = "all-services"
                  dst_type     = "SERVICE_CIDR_BLOCK"
                  dst_port_min = 443
                  dst_port_max = 443
                }
              }
            }

            # ------------------------------------------------------------------
            # BASTION-NSG (optional - uncomment when needed for secure SSH access)
            # ------------------------------------------------------------------
            # BASTION-NSG = {
            #   display_name = "test-bastion-nsg"
            #
            #   ingress_rules = {
            #     # 🛡️ CIS COMPLIANT: SSH only from specific CIDR (NOT 0.0.0.0/0)
            #     FROM-ADMIN-SSH = {
            #       description  = "Allow SSH from trusted admin IPs only"
            #       stateless    = false
            #       protocol     = "TCP"
            #       src          = "<REPLACE-WITH-YOUR-ADMIN-IP>/32" # 🔒 Your office/VPN IP
            #       src_type     = "CIDR_BLOCK"
            #       dst_port_min = 22
            #       dst_port_max = 22
            #     }
            #   }
            #
            #   egress_rules = {
            #     TO-APP-SSH = {
            #       description  = "Allow SSH to App tier"
            #       stateless    = false
            #       protocol     = "TCP"
            #       dst          = "APP-NSG"
            #       dst_type     = "NETWORK_SECURITY_GROUP"
            #       dst_port_min = 22
            #       dst_port_max = 22
            #     }
            #     TO-DB-SSH = {
            #       description  = "Allow SSH to DB tier"
            #       stateless    = false
            #       protocol     = "TCP"
            #       dst          = "DB-NSG"
            #       dst_type     = "NETWORK_SECURITY_GROUP"
            #       dst_port_min = 22
            #       dst_port_max = 22
            #     }
            #     TO-OSN = {
            #       description  = "Allow HTTPS to Oracle Services Network"
            #       stateless    = false
            #       protocol     = "TCP"
            #       dst          = "all-services"
            #       dst_type     = "SERVICE_CIDR_BLOCK"
            #       dst_port_min = 443
            #       dst_port_max = 443
            #     }
            #   }
            # }
          }

          # --------------------------------------------------------------------
          # GATEWAYS
          # --------------------------------------------------------------------
          vcn_specific_gateways = {

            # Internet Gateway (for public subnet)
            internet_gateways = {
              INTERNET-GATEWAY = {
                display_name = "test-internet-gateway"
                enabled      = true
              }
            }

            # NAT Gateway (for private subnets to access internet)
            nat_gateways = {
              NAT-GATEWAY = {
                display_name  = "test-nat-gateway"
                block_traffic = false
              }
            }

            # Service Gateway (for private access to OCI services)
            service_gateways = {
              SERVICE-GATEWAY = {
                display_name = "test-service-gateway"
                services     = "all-services" # Access all OCI services in region
              }
            }
          }
        }
      }

      # ========================================================================
      # DYNAMIC ROUTING GATEWAYS (DRG) - Optional
      # ========================================================================
      # Uncomment if you need:
      # - VCN-to-VCN peering
      # - On-premises connectivity (IPSec VPN or FastConnect)
      # - Transit routing
      # ========================================================================
      # non_vcn_specific_gateways = {
      #   dynamic_routing_gateways = {
      #     TEST-DRG = {
      #       display_name = "test-drg"
      #       drg_attachments = {
      #         TEST-VCN-ATTACH = {
      #           display_name = "test-vcn-attachment"
      #           network_details = {
      #             attached_resource_key = "TEST-VCN"
      #             type = "VCN"
      #           }
      #         }
      #       }
      #     }
      #   }
      # }

    } # end test category

  } # end network_configuration_categories

} # end network_configuration
