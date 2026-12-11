terraform {
  required_providers {
    vkcs = {
      source = "vk-cs/vkcs"
    }
  }
}



provider "vkcs" {}
resource "vkcs_networking_network" "net" {
  name = "net"
}

resource "vkcs_networking_subnet" "sub" {
  name       = "sub"
  network_id = vkcs_networking_network.net.id
  cidr       = "10.10.0.0/24"
}

data "vkcs_networking_network" "ext" {
  name = "internet"
}

resource "vkcs_networking_router" "rtr" {
  name                = "rtr"
  external_network_id = data.vkcs_networking_network.ext.id
}

resource "vkcs_networking_router_interface" "rif" {
  router_id = vkcs_networking_router.rtr.id
  subnet_id = vkcs_networking_subnet.sub.id
}

resource "vkcs_networking_secgroup" "sg" {
  name = "sg"
}

resource "vkcs_networking_secgroup_rule" "ssh" {
  security_group_id = vkcs_networking_secgroup.sg.id
  direction         = "ingress"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
}



resource "vkcs_compute_keypair" "key" {
  name       = "key"
  public_key = file(pathexpand("~/.ssh/id_rsa.pub"))
}
data "vkcs_images_image" "img" {
  visibility = "public"
  default    = true
  properties = {
    mcs_os_distro  = "debian"
    mcs_os_version = "12"
  }
}

resource "vkcs_compute_instance" "vm" {
  name               = "vm1"
  flavor_name        = "Basic-1-2-20"
  availability_zone  = "MS1"
  key_pair           = vkcs_compute_keypair.key.name
  security_group_ids = [vkcs_networking_secgroup.sg.id]

  block_device {
    uuid                  = data.vkcs_images_image.img.id
    source_type           = "image"
    destination_type      = "volume"
    volume_size           = 10
    volume_type           = "ceph-ssd"
    delete_on_termination = true
  }

  network {
    uuid = vkcs_networking_network.net.id
  }

  depends_on = [vkcs_networking_router_interface.rif]
}

resource "vkcs_compute_instance" "vm2" {
  name               = "vm2"
  flavor_name        = "Basic-1-2-20"
  availability_zone  = "MS1"
  key_pair           = vkcs_compute_keypair.key.name
  security_group_ids = [vkcs_networking_secgroup.sg.id]

  block_device {
    uuid                  = data.vkcs_images_image.img.id
    source_type           = "image"
    destination_type      = "volume"
    volume_size           = 10
    volume_type           = "ceph-ssd"
    delete_on_termination = true
  }

  network {
    uuid        = vkcs_networking_network.net.id
    fixed_ip_v4 = "10.10.0.66"
  }

  depends_on = [vkcs_networking_router_interface.rif]
}

resource "vkcs_compute_instance" "vm3" {
  name               = "vm3"
  flavor_name        = "Basic-1-2-20"
  availability_zone  = "MS1"
  key_pair           = vkcs_compute_keypair.key.name
  security_group_ids = [vkcs_networking_secgroup.sg.id]

  block_device {
    uuid                  = data.vkcs_images_image.img.id
    source_type           = "image"
    destination_type      = "volume"
    volume_size           = 10
    volume_type           = "ceph-ssd"
    delete_on_termination = true
  }

  network {
    uuid        = vkcs_networking_network.net.id
    fixed_ip_v4 = "10.10.0.67"
  }

  user_data = <<-EOF
    #!/bin/bash
    echo '${filebase64("${path.module}/ballright.py")}' | base64 -d > /opt/ballright.py
    systemd-run --unit=ballright /usr/bin/python3 /opt/ballright.py
  EOF

  depends_on = [vkcs_networking_router_interface.rif]
}



resource "vkcs_networking_secgroup_rule" "http" {
  security_group_id = vkcs_networking_secgroup.sg.id
  direction = "ingress"
  protocol = "tcp"
  port_range_min = 8080
  port_range_max = 8080
  remote_ip_prefix = "10.10.0.67/32"
}

resource "vkcs_networking_secgroup_rule" "bal" {
  security_group_id = vkcs_networking_secgroup.sg.id
  direction = "ingress"
  protocol = "tcp"
  port_range_min = 8000
  port_range_max = 8000
  remote_ip_prefix = "10.10.0.0/24"
}
