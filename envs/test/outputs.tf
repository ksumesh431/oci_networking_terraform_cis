# Copyright (c) 2024, Oracle and/or its affiliates.
# Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl.

# =============================================================================
# NETWORK MODULE OUTPUTS
# =============================================================================
# These outputs expose the resources created by the OCI Landing Zone module.
# Use these outputs to reference resources in other Terraform configurations
# or to display important information after terraform apply.
# =============================================================================

# -----------------------------------------------------------------------------
# Complete Provisioned Resources (for debugging/reference)
# -----------------------------------------------------------------------------
output "provisioned_networking_resources" {
  description = "All networking resources provisioned by the module."
  value       = module.oci_lz_network.provisioned_networking_resources
}

# -----------------------------------------------------------------------------
# VCN Outputs
# -----------------------------------------------------------------------------
output "vcns" {
  description = "Map of all VCNs created, keyed by VCN key."
  value       = module.oci_lz_network.provisioned_networking_resources.vcns
}

# -----------------------------------------------------------------------------
# Subnet Outputs
# -----------------------------------------------------------------------------
output "subnets" {
  description = "Map of all subnets created, keyed by subnet key."
  value       = module.oci_lz_network.provisioned_networking_resources.subnets
}

# -----------------------------------------------------------------------------
# Network Security Group Outputs
# -----------------------------------------------------------------------------
output "network_security_groups" {
  description = "Map of all NSGs created, keyed by NSG key."
  value       = module.oci_lz_network.provisioned_networking_resources.network_security_groups
}

# -----------------------------------------------------------------------------
# Gateway Outputs
# -----------------------------------------------------------------------------
output "internet_gateways" {
  description = "Map of all Internet Gateways created."
  value       = module.oci_lz_network.provisioned_networking_resources.internet_gateways
}

output "nat_gateways" {
  description = "Map of all NAT Gateways created."
  value       = module.oci_lz_network.provisioned_networking_resources.nat_gateways
}

output "service_gateways" {
  description = "Map of all Service Gateways created."
  value       = module.oci_lz_network.provisioned_networking_resources.service_gateways
}

# -----------------------------------------------------------------------------
# Route Table Outputs
# -----------------------------------------------------------------------------
output "route_tables" {
  description = "Map of all route tables created."
  value       = module.oci_lz_network.provisioned_networking_resources.route_tables
}

# -----------------------------------------------------------------------------
# Security List Outputs
# -----------------------------------------------------------------------------
output "security_lists" {
  description = "Map of all security lists created."
  value       = module.oci_lz_network.provisioned_networking_resources.security_lists
}

# -----------------------------------------------------------------------------
# DHCP Options Outputs
# -----------------------------------------------------------------------------
output "dhcp_options" {
  description = "Map of all DHCP options created."
  value       = module.oci_lz_network.provisioned_networking_resources.dhcp_options
}
