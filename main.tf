# Merge all nodes
locals {
  all_nodes = merge(var.masters, var.workers)
  delay_seconds = 10
}

# --- Create VMs ---
resource "proxmox_vm_qemu" "k3s_vm" {
  for_each = local.all_nodes

  vmid        = each.value.id
  name        = each.key
  target_node = "pve"
  clone       = "debian12-cloudinit"
  onboot      = true
  agent       = 1

  ciuser      = "ansible"
  sshkeys     = var.ssh_keys
  
  cicustom    = "vendor=local:snippets/qemu-guest-agent.yml" # /var/lib/vz/snippets/qemu-guest-agent.yml
  ciupgrade   = true	
  
  cores       = 2
  sockets     = 1
  memory      = 8192
  os_type     = "cloud-init"
  cpu_type    = "host"
  scsihw      = "virtio-scsi-single"
  
# Most cloud-init images require a serial device for their display
  serial {
	id = 0
  }
	
  network {
    id     = 0
    model  = "virtio"
    bridge = "vmbr0"	     
  }
  ipconfig0   = "ip=${each.value.ip}/24,gw=192.168.1.1"
  nameserver  = "192.168.1.1 8.8.8.8"
  skip_ipv6   = true
   
  disks {
    scsi {
      scsi0 {
        disk {
          size     = "20G"
          storage  = "local-lvm"
          discard  = true
          iothread = true
        }
      }
    }
    ide {
      # Some images require a cloud-init disk on the IDE controller, others on the SCSI or SATA controller
      ide1 {
        cloudinit {
          storage  = "local-lvm"
        }
      }
    }
  }
  
  boot = "order=scsi0"
  
  lifecycle {
    ignore_changes = [
        disks,
        target_node,
        sshkeys,
        network
    ]
  }
}

# --- Update known_hosts locally ---
resource "null_resource" "update_known_hosts" {
  for_each = local.all_nodes

  depends_on = [proxmox_vm_qemu.k3s_vm]

  provisioner "local-exec" {
    command = <<-EOT
      known_hosts_file="$HOME/.ssh/known_hosts"
      IP=${each.value.ip}

      echo "Updating known_hosts for  ($IP)..."

      # Remove old host entries
      ssh-keygen -R "$IP" -f "$known_hosts_file"
      
      # Add fresh host keys
      ssh-keyscan "$IP" >> "$known_hosts_file"    
      
      sleep ${local.delay_seconds}  

      echo "✔ $IP updated."
    EOT
    interpreter = ["/bin/bash", "-c"]
  }
}
