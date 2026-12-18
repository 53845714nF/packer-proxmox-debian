<div align="center">
    <h1>📋 Plantilla de Debian con Packer para Proxmox</h1>
    <p>
        <a href="Readme.md">English</a> | <a href="Readme.de-DE.md">Deutsch</a> | <b>Español</b>
    </p>
</div>

Este proyecto proporciona archivos de Packer para construir una imagen básica de Debian 13 para su uso en un sistema Proxmox.
Úselo tal cual o como punto de partida para una imagen más personalizada.

* El sistema base se instala con `qemu-guest-agent` y `cloud-init`.
* La instalación se configura mediante el archivo preseed `debian/http/ks.cfg`.
* La contraseña de `root` `packer` solo se usa durante la construcción. Al final se bloquea la contraseña de root y se desactiva de nuevo el inicio de sesión SSH de root con contraseña.
* Configure usuarios, contraseñas y claves SSH mediante `cloud-init` (interfaz de Proxmox o, p. ej., Terraform) al crear una nueva VM a partir de la plantilla.

Esto ha sido probado en Proxmox 9.3.1.

## ⚙️ Configuración

Para utilizar esto necesitará:

* Un sistema [Proxmox](https://www.proxmox.com/en/) funcionando
* [Packer](https://packer.io). Este proyecto ha sido probado con la versión 1.16.3 de Packer
* La [ISO de Debian](https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/debian-13.8.0-amd64-netinst.iso) cargada en su sistema Proxmox

La forma más sencilla de obtener el archivo ISO en su sistema Proxmox es la opción "Download from URL" del almacenamiento que configuró para los archivos ISO.

## 🔨 Construcción de una imagen

Cree un archivo `variables.pkrvars.hcl` y configure las variables. Puede usar `example_variables.pkrvars.hcl` como punto de partida.

> [!IMPORTANT]  
> El instalador descarga el archivo preseed de un pequeño servidor HTTP que Packer inicia en su equipo. Desactive el firewall de su sistema mientras se ejecuta la construcción con Packer.

### Uso del Makefile

Ejecute `make` para construir la plantilla.

### Variables en esta plantilla

* `proxmox_url` - Una cadena en este formato: `https://0.0.0.0:8006/api2/json`
* `username` - Una cadena en este formato: `packer@pve!packer`
* `token` - Su token secreto como cadena
* `node` - Nombre de su nodo como cadena
* `proxmox_storage_pool` - Nombre del pool de almacenamiento como cadena
* `vm_id` - El ID de la VM como cadena

> [!NOTE]  
> Al crear un token de API de Proxmox, establezca "Privilege Separation" en No.

## 👀 Después de construir la imagen

La plantilla ya incluye una unidad cloud-init. Configure en ella un usuario, una contraseña y/o una clave SSH; de lo contrario no podrá iniciar sesión en las nuevas VMs. Para más detalles, consulte [Proxmox Wiki: Cloud-Init Support](https://pve.proxmox.com/wiki/Cloud-Init_Support).

### Configuración propia de cloud-init (opcional)

Para tener más control (varios usuarios, paquetes, salt-minion, ...) puede usar su propio archivo user-data de cloud-init.
Hay un ejemplo en [`examples/cloud-init-user-data.yaml`](examples/cloud-init-user-data.yaml); el uso se describe al principio del archivo.
En resumen: cópielo a un almacenamiento de snippets en el host Proxmox y asígnelo con `qm set <vmid> --cicustom "user=local:snippets/user-data.yaml"`.
El mismo archivo también se puede usar con Terraform.

> [!NOTE]  
> Con un archivo user-data propio, se ignoran el usuario, la contraseña y la clave SSH de la pestaña cloud-init de Proxmox.

## 🤝 Agradecimientos

Gracias a Dustin Rue, quien construyó algo similar para [CentOS/Rocky/Ubuntu](https://github.com/dustinrue/proxmox-packer).
