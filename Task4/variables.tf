variable "zone" {
  description = "Availability zone"
  type        = string
  default     = "ru-central1-a"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC network"
  type        = string
  default     = "10.10.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for subnet"
  type        = string
  default     = "10.10.1.0/24"
}

variable "ssh_public_key" {
  description = "Path to SSH public key file"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "instance_configs" {
  description = "Configuration for each VM instance"
  type = map(object({
    name         = string
    platform_id  = string
    cores        = number
    memory       = number
    boot_disk_gb = number
    data_disk_gb = number
  }))
  default = {
    fintech = {
      name         = "future20-fintech"
      platform_id  = "standard-v3"
      cores        = 4
      memory       = 16
      boot_disk_gb = 50
      data_disk_gb = 100
    }
    clinic = {
      name         = "future20-clinic"
      platform_id  = "standard-v3"
      cores        = 4
      memory       = 16
      boot_disk_gb = 50
      data_disk_gb = 200
    }
    ai = {
      name         = "future20-ai"
      platform_id  = "standard-v3"
      cores        = 8
      memory       = 32
      boot_disk_gb = 50
      data_disk_gb = 150
    }
    integration = {
      name         = "future20-integration"
      platform_id  = "standard-v3"
      cores        = 2
      memory       = 8
      boot_disk_gb = 50
      data_disk_gb = 100
    }
  }
}