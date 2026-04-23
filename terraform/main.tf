terraform {
  required_providers {
    nirvana = {
      source = "nirvana-labs/nirvana"
    }
  }
}

provider "nirvana" {}

# VPC for MongoDB Replica Set
resource "nirvana_networking_vpc" "mongodb" {
  name        = var.vpc_name
  region      = var.region
  project_id  = var.project_id
  subnet_name = "${var.vpc_name}-subnet"
  tags        = var.tags
}

# Firewall rule - SSH access
resource "nirvana_networking_firewall_rule" "mongodb_ssh" {
  vpc_id              = nirvana_networking_vpc.mongodb.id
  name                = "mongodb-ssh"
  protocol            = "tcp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.mongodb.subnet.cidr
  destination_ports   = ["22"]
  tags                = var.tags
}

# Firewall rule - MongoDB (internal)
resource "nirvana_networking_firewall_rule" "mongodb_internal" {
  vpc_id              = nirvana_networking_vpc.mongodb.id
  name                = "mongodb-internal"
  protocol            = "tcp"
  source_address      = nirvana_networking_vpc.mongodb.subnet.cidr
  destination_address = nirvana_networking_vpc.mongodb.subnet.cidr
  destination_ports   = ["27017"]
  tags                = var.tags
}

# Firewall rule - MongoDB (external - for client access)
resource "nirvana_networking_firewall_rule" "mongodb_external" {
  vpc_id              = nirvana_networking_vpc.mongodb.id
  name                = "mongodb-external"
  protocol            = "tcp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.mongodb.subnet.cidr
  destination_ports   = ["27017"]
  tags                = var.tags
}

# MongoDB Node 1 (Primary)
resource "nirvana_compute_vm" "mongodb_1" {
  name              = "${var.vm_name_prefix}-1"
  project_id        = var.project_id
  region            = var.region
  subnet_id         = nirvana_networking_vpc.mongodb.subnet.id
  public_ip_enabled = true
  os_image_name     = var.os_image
  instance_type     = var.instance_type

  boot_volume = {
    size = var.boot_volume_size
    type = "abs"
    tags = var.tags
  }

  ssh_key = {
    public_key = var.ssh_public_key
  }

  tags = var.tags
}

# MongoDB Node 2
resource "nirvana_compute_vm" "mongodb_2" {
  name              = "${var.vm_name_prefix}-2"
  project_id        = var.project_id
  region            = var.region
  subnet_id         = nirvana_networking_vpc.mongodb.subnet.id
  public_ip_enabled = true
  os_image_name     = var.os_image
  instance_type     = var.instance_type

  boot_volume = {
    size = var.boot_volume_size
    type = "abs"
    tags = var.tags
  }

  ssh_key = {
    public_key = var.ssh_public_key
  }

  tags = var.tags
}

# MongoDB Node 3
resource "nirvana_compute_vm" "mongodb_3" {
  name              = "${var.vm_name_prefix}-3"
  project_id        = var.project_id
  region            = var.region
  subnet_id         = nirvana_networking_vpc.mongodb.subnet.id
  public_ip_enabled = true
  os_image_name     = var.os_image
  instance_type     = var.instance_type

  boot_volume = {
    size = var.boot_volume_size
    type = "abs"
    tags = var.tags
  }

  ssh_key = {
    public_key = var.ssh_public_key
  }

  tags = var.tags
}
