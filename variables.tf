variable "region" {
  description = "OCI region where all resources will be created."
  type        = string
  default     = "eu-frankfurt-1"
}

variable "config_file_profile" {
  description = "OCI CLI config file profile to use for authentication."
  type        = string
  default     = "DEFAULT"
}

variable "compartment_ocid" {
  description = "OCID of the compartment where all resources will be created."
  type        = string
}

variable "freeform_tags" {
  description = "Freeform key-value tags to apply to all resources."
  type        = map(string)
  default     = {}
}

variable "defined_tags" {
  description = "Defined tags (namespace-scoped) to apply to all resources."
  type        = map(string)
  default     = {}
}

variable "display_name" {
  description = "Display name prefix used for the instance and all associated resources."
  type        = string
  default     = "vbox-lab"
}

variable "instance_ad_number" {
  description = "Availability domain number (1, 2, or 3) where the instance will be placed."
  type        = number
  default     = 1
}

variable "shape" {
  description = "Compute shape for the instance. Use a flex shape (e.g. VM.Standard.E4.Flex) for configurable OCPUs/memory."
  type        = string
  default     = "VM.Standard.E5.Flex"
}

variable "ocpus" {
  description = "Number of OCPUs to allocate. Ignored for fixed shapes."
  type        = number
  default     = 2
}

variable "memory_in_gbs" {
  description = "Amount of memory in GBs to allocate. Ignored for fixed shapes."
  type        = number
  default     = 16
}

variable "os_version" {
  description = "Oracle Linux major version to use for the boot image (e.g. '9' or '8')."
  type        = string
  default     = "9"
}

variable "boot_volume_size_in_gbs" {
  description = "Size of the boot volume in GB. Minimum is 50 GB."
  type        = number
  default     = 500
}

variable "ssh_public_key" {
  description = "SSH public key content to be added to the instance's authorized_keys for the opc user."
  type        = string
}

variable "ssh_ingress_cidr" {
  description = "CIDR block allowed to connect over SSH (port 22). Restrict to your IP in production."
  type        = string
  default     = "0.0.0.0/0"
}

variable "vnc_ingress_cidr" {
  description = "CIDR block allowed to connect over VNC. Restrict to your IP in production."
  type        = string
  default     = "0.0.0.0/0"
}

variable "vnc_password" {
  description = "Password for the TigerVNC session. Must be 6–8 characters (VNC protocol limit)."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.vnc_password) >= 6 && length(var.vnc_password) <= 8
    error_message = "vnc_password must be between 6 and 8 characters (TigerVNC requirement)."
  }
}

variable "vnc_display" {
  description = "VNC display number (e.g. ':1'). Display :1 maps to port 5901."
  type        = string
  default     = ":1"
}

variable "vnc_port" {
  description = "TCP port for the VNC server. Port 5901 corresponds to display :1."
  type        = number
  default     = 5901
}

variable "vnc_resolution" {
  description = "VNC session resolution in WxH format."
  type        = string
  default     = "1280x1024"
}

variable "virtualbox_version" {
  description = "VirtualBox major.minor version to install (e.g. '7.1')."
  type        = string
  default     = "7.1"
}
