output "vpc_network_id" {
  value       = yandex_vpc_network.main.id
  description = "ID of the VPC network"
}

output "subnet_id" {
  value       = yandex_vpc_subnet.main.id
  description = "ID of the subnet"
}

output "security_group_id" {
  value       = yandex_vpc_security_group.main.id
  description = "ID of the security group"
}

output "instance_ips" {
  value = {
    for k, v in yandex_compute_instance.domain :
    k => v.network_interface.0.nat_ip_address
  }
  description = "Public IPs of all VMs"
}

output "instance_internal_ips" {
  value = {
    for k, v in yandex_compute_instance.domain :
    k => v.network_interface.0.ip_address
  }
  description = "Internal IPs of all VMs"
}

output "media_bucket_name" {
  value       = yandex_storage_bucket.medical_media.bucket
  description = "Name of the S3 bucket for medical media"
}

output "kms_key_id" {
  value       = yandex_kms_symmetric_key.media_key.id
  description = "ID of the KMS key for encryption"
}