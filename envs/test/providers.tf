# Copyright (c) 2024, Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

# =============================================================================
# TERRAFORM & PROVIDER CONFIGURATION
# =============================================================================

terraform {
  required_version = "~> 1.14.0"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 7.27.0" # Version 6.x+ required for security_attributes support
    }
  }

  # -----------------------------------------------------------------------------
  # OPTIONAL: Remote State Storage in OCI Object Storage
  # Uncomment and configure for production environments
  # -----------------------------------------------------------------------------
  # backend "s3" {
  #   bucket                      = "terraform-state-bucket"
  #   key                         = "poc-oci-network/test/terraform.tfstate"
  #   region                      = "us-ashburn-1"
  #   endpoint                    = "https://<namespace>.compat.objectstorage.<region>.oraclecloud.com"
  #   shared_credentials_file     = "~/.oci/config"
  #   skip_region_validation      = true
  #   skip_credentials_validation = true
  #   skip_metadata_api_check     = true
  #   force_path_style            = true
  # }
}

# =============================================================================
# OCI PROVIDER CONFIGURATION
# =============================================================================
# Authentication can be done via:
# 1. terraform.tfvars (user_ocid, fingerprint, private_key_path)
# 2. Environment variables (TF_VAR_*)
# 3. OCI CLI config file (~/.oci/config)
# 4. Instance Principal (when running on OCI compute)
# =============================================================================

provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.region
}

# -----------------------------------------------------------------------------
# Home Region Provider (required for IAM operations)
# -----------------------------------------------------------------------------
provider "oci" {
  alias            = "home"
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.home_region != null ? var.home_region : var.region
}
