output "instance_id" {
  description = "OCID of the compute instance."
  value       = oci_core_instance.instance.id
}

output "boot_image_id" {
  description = "OCID of the Oracle Linux platform image resolved at plan time."
  value       = data.oci_core_images.oracle_linux.images[0].id
}

output "boot_image_display_name" {
  description = "Display name of the Oracle Linux platform image resolved at plan time."
  value       = data.oci_core_images.oracle_linux.images[0].display_name
}

output "instance_public_ip" {
  description = "Public IP address of the OCI instance."
  value       = oci_core_instance.instance.public_ip
}

output "instance_private_ip" {
  description = "Private IP address of the OCI instance."
  value       = oci_core_instance.instance.private_ip
}

output "vnc_connection" {
  description = "VNC connection address (<public-ip>:<port>). Use a VNC client to connect."
  value       = "${oci_core_instance.instance.public_ip}:${var.vnc_port}"
}

output "ssh_command" {
  description = "SSH command to connect to the instance as the opc user."
  value       = "ssh opc@${oci_core_instance.instance.public_ip}"
}
