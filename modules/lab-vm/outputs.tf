# =============================================================================
# LAB VM MODULE - OUTPUTS
# =============================================================================

output "vm_id" {
  description = "Virtual machine resource ID."
  value       = azurerm_windows_virtual_machine.this.id
}

output "vm_name" {
  description = "Virtual machine name."
  value       = azurerm_windows_virtual_machine.this.name
}

output "private_ip_address" {
  description = "Private IP address."
  value       = azurerm_network_interface.this.private_ip_address
}

output "public_ip_address" {
  description = "Public IP address when enabled."
  value       = var.enable_public_ip ? azurerm_public_ip.this[0].ip_address : null
}

output "vnet_id" {
  description = "VNet resource ID."
  value       = azurerm_virtual_network.this.id
}

output "subnet_id" {
  description = "Subnet resource ID."
  value       = azurerm_subnet.this.id
}

