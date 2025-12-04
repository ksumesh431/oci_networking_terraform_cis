# Copyright (c) 2024, Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

# =============================================================================
# OCI LANDING ZONE NETWORKING MODULE
# =============================================================================
# This module creates CIS-compliant OCI networking infrastructure.
# All configuration is driven by the network_configuration variable,
# which is defined in terraform.tfvars (single source of truth).
#
# Documentation: https://github.com/oci-landing-zones/terraform-oci-modules-networking
# =============================================================================

module "oci_lz_network" {
  # ---------------------------------------------------------------------------
  # Module Source
  # ---------------------------------------------------------------------------
  # Using the official OCI Landing Zones Networking Module from GitHub.
  # Pin to a specific version for production stability.
  # Check releases: https://github.com/oci-landing-zones/terraform-oci-modules-networking/releases
  # ---------------------------------------------------------------------------
  source = "github.com/oci-landing-zones/terraform-oci-modules-networking?ref=v0.7.8"

  # ---------------------------------------------------------------------------
  # Required Inputs
  # ---------------------------------------------------------------------------
  network_configuration = var.network_configuration
}
