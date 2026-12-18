<div align="center">
    <h1>📋 Debian Template using Packer for Proxmox</h1>
    <p>
        <b>English</b> | <a href="Readme.de-DE.md">Deutsch</a> | <a href="README.es-ES.md">Español</a>
    </p>
</div>

This project provides Packer files to build a basic image of Debian 13 for use on a Proxmox system.
Use it as is or as a starting point for a more fully customized image.

* The base system is installed with `qemu-guest-agent` and `cloud-init`.
* The installation is configured via the preseed file `debian/http/ks.cfg`.
* The root password `packer` is only used during the build. At the end, the root password is locked and SSH root login with a password is disabled again.
* Configure users, passwords and SSH keys via `cloud-init` (Proxmox UI or e.g. Terraform) when you create a new VM from the template.

This has been tested on Proxmox 9.3.1.

## ⚙️ Setup

To use this you will need:

* A working [Proxmox](https://www.proxmox.com/en/) system
* [Packer](https://packer.io). This project is tested with Packer version 1.16.3
* The [Debian ISO](https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/debian-13.8.0-amd64-netinst.iso) uploaded to your Proxmox system

The simplest way to get the ISO file onto your Proxmox system is the "Download from URL" option of the storage you configured for ISO files.

## 🔨 Building an Image

Create a `variables.pkrvars.hcl` file and set the variables. You can use `example_variables.pkrvars.hcl` as a starting point.

> [!IMPORTANT]  
> The installer downloads the preseed file from a small HTTP server that Packer starts on your machine. Disable the firewall on your system while the Packer build is running.

### Using the Makefile

Run `make` to build the template.

### Variables in this Template

* `proxmox_url` - A string in this format: `https://0.0.0.0:8006/api2/json`
* `username` - A string in this format: `packer@pve!packer`
* `token` - Your secret token as a string
* `node` - Name of your node as a string
* `proxmox_storage_pool` - Name of the storage pool as a string
* `vm_id` - The ID of the VM as a string

> [!NOTE]  
> When creating a Proxmox API token, set "Privilege Separation" to No.

## 👀 After the Image Is Built

The template already contains a cloud-init drive. Set a user, password and/or SSH key in its cloud-init settings, otherwise you will not be able to log in to new VMs. For details see [Proxmox Wiki: Cloud-Init Support](https://pve.proxmox.com/wiki/Cloud-Init_Support).

### Custom cloud-init Configuration (optional)

For more control (several users, packages, salt-minion, ...) you can use your own cloud-init user-data file.
An example is provided in [`examples/cloud-init-user-data.yaml`](examples/cloud-init-user-data.yaml); the usage is described at the top of the file.
In short: copy it to a snippets storage on the Proxmox host and attach it with `qm set <vmid> --cicustom "user=local:snippets/user-data.yaml"`.
The same file can be used with Terraform.

> [!NOTE]  
> With a custom user-data file, the user, password and SSH key set in the Proxmox cloud-init tab are ignored.

## 🤝 Acknowledgement

Thanks to Dustin Rue, who built something similar for [CentOS/Rocky/Ubuntu](https://github.com/dustinrue/proxmox-packer).
