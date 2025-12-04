# Copyright (c) 2024, Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

# =============================================================================
# PROVIDER AUTHENTICATION VARIABLES
# =============================================================================
# These values should be set in terraform.tfvars
# NEVER commit actual credentials to version control!
# =============================================================================

variable "tenancy_ocid" {
  description = "The OCID of the tenancy. Get this from OCI Console > Profile > Tenancy."
  type        = string
}

variable "user_ocid" {
  description = "The OCID of the user. Get this from OCI Console > Profile > My Profile."
  type        = string
}

variable "fingerprint" {
  description = "The fingerprint of the API signing key. Get this from OCI Console > Profile > API Keys."
  type        = string
}

variable "private_key_path" {
  description = "The path to the private key file for API signing."
  type        = string
}

variable "private_key_password" {
  description = "The password for the private key, if encrypted."
  type        = string
  default     = null
  sensitive   = true
}

variable "region" {
  description = "The OCI region where resources will be created (e.g., us-ashburn-1, eu-frankfurt-1)."
  type        = string
}

variable "home_region" {
  description = "The home region of the tenancy (required for IAM operations). Defaults to 'region' if not specified."
  type        = string
  default     = null
}

# =============================================================================
# NETWORK CONFIGURATION VARIABLE
# =============================================================================
# This is the main input for the OCI Landing Zone Networking Module.
# The entire network topology is defined in terraform.tfvars.
# See: https://github.com/oci-landing-zones/terraform-oci-modules-networking
# =============================================================================

variable "network_configuration" {
  description = <<-EOT
    The network configuration for the OCI Landing Zone Networking Module.
    This complex object defines the entire network topology including:
    - VCNs (Virtual Cloud Networks)
    - Subnets
    - Network Security Groups (NSGs)
    - Route Tables
    - Gateways (Internet, NAT, Service, DRG)
    - DHCP Options
    
    When default_enable_cis_checks is true, the module validates:
    - No 0.0.0.0/0 ingress on SSH (22) or RDP (3389)
    - Proper security rule configurations
  EOT
  type        = any
  default     = null
}
