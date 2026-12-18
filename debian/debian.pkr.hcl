# Variabels to keep Proxmox Host/Tokens secret
variable "proxmox_url" {
    type = string
}

variable "node" {
    type = string
}

variable "username" {
    type = string
}

variable "token" {
    type = string
    sensitive = true
}

variable "proxmox_storage_pool" {
  type    = string
  default = "local-lvm"
}

variable "proxmox_iso_pool" {
  type    = string
  default = "local:iso"
}

variable "debian_image" {
  type    = string
  default = "debian-13.8.0-amd64-netinst.iso"
}

variable "vm_id" {
  type    = string
  default = ""
}

source "proxmox-iso" "debian" {
    
    # Proxmox Settings
    proxmox_url              = "${var.proxmox_url}"
    node                     = "${var.node}"
    username                 = "${var.username}"
    token                    = "${var.token}" 
    insecure_skip_tls_verify = true

    # VM General Settings
    vm_id                = "${var.vm_id}"
    vm_name              = "debian-template"
    template_description = "Debian 13 Server Image"
    os                   = "l26"
    machine              = "q35"
    cores                = "4"
    memory               = "2048"
    bios                 = "ovmf"
    qemu_agent           = true
    scsi_controller      = "virtio-scsi-pci"
    
    efi_config {
        efi_storage_pool  = "${var.proxmox_storage_pool}"
        pre_enrolled_keys = true
        efi_format        = "raw"
        efi_type          = "4m"
    }

    boot_iso {
        iso_file = "${var.proxmox_iso_pool}/${var.debian_image}"
        unmount  = true
    }

    disks {
        disk_size = "40G"
        format = "raw"
        storage_pool = "${var.proxmox_storage_pool}"
        type = "virtio"
    }

    network_adapters {
        bridge = "vmbr0"
        model  = "virtio"
        firewall = false
    } 

    # VM Cloud-Init Settings
    cloud_init              = true
    cloud_init_storage_pool = "${var.proxmox_storage_pool}"

    # PACKER Boot Commands
    boot_command = [
        "<wait3>c<wait3>",
        "linux /install.amd/vmlinuz auto-install/enable=true priority=critical ",
        "DEBIAN_FRONTEND=text preseed/url=http://{{ .HTTPIP }}:{{ .HTTPPort }}/ks.cfg noprompt<enter>",
        "initrd /install.amd/initrd.gz<enter>",
        "boot<enter>"
    ]

    # PACKER Autoinstall Settings
    http_directory = "debian/http"

    ssh_username = "root"
    ssh_password = "packer"
    ssh_timeout = "20m"
}

build {
    sources = ["source.proxmox-iso.debian"]

    # Restrict cloud-init to the datasources Proxmox provides
    provisioner "file" {
        source      = "debian/files/99-pve.cfg"
        destination = "/etc/cloud/cloud.cfg.d/99-pve.cfg"
    }

    # Replace the installer's sources.list with deb822 sources
    provisioner "file" {
        source      = "debian/files/debian.sources"
        destination = "/etc/apt/sources.list.d/debian.sources"
    }

    # Harden and clean up the template. This must run last: it locks the
    # root password and removes host keys / machine-id for cloning.
    provisioner "shell" {
        inline = [
            "rm -f /etc/apt/sources.list",
            "sed -i 's/^PermitRootLogin yes$/#PermitRootLogin prohibit-password/' /etc/ssh/sshd_config",
            "passwd -l root",
            "apt-get -y autoremove --purge",
            "apt-get -y clean",
            "cloud-init clean --logs",
            "rm -f /etc/ssh/ssh_host_*",
            "truncate -s 0 /etc/machine-id",
            "sync"
        ]
    }
}
