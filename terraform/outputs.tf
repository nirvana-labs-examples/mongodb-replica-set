output "mongodb_1_public_ip" {
  description = "Public IP of MongoDB node 1"
  value       = nirvana_compute_vm.mongodb_1.public_ip
}

output "mongodb_1_private_ip" {
  description = "Private IP of MongoDB node 1"
  value       = nirvana_compute_vm.mongodb_1.private_ip
}

output "mongodb_2_public_ip" {
  description = "Public IP of MongoDB node 2"
  value       = nirvana_compute_vm.mongodb_2.public_ip
}

output "mongodb_2_private_ip" {
  description = "Private IP of MongoDB node 2"
  value       = nirvana_compute_vm.mongodb_2.private_ip
}

output "mongodb_3_public_ip" {
  description = "Public IP of MongoDB node 3"
  value       = nirvana_compute_vm.mongodb_3.public_ip
}

output "mongodb_3_private_ip" {
  description = "Private IP of MongoDB node 3"
  value       = nirvana_compute_vm.mongodb_3.private_ip
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = nirvana_networking_vpc.mongodb.subnet.cidr
}

output "replica_set_connection_string" {
  description = "MongoDB replica set connection string (using private IPs)"
  value       = "mongodb://${nirvana_compute_vm.mongodb_1.private_ip}:27017,${nirvana_compute_vm.mongodb_2.private_ip}:27017,${nirvana_compute_vm.mongodb_3.private_ip}:27017/?replicaSet=rs0"
}
