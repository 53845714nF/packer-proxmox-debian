<div align="center">
    <h1>📋 Debian-Vorlage mit Packer für Proxmox</h1>
    <p>
        <a href="Readme.md">English</a> | <b>Deutsch</b> | <a href="README.es-ES.md">Español</a>
    </p>
</div>

Dieses Projekt stellt Packer-Dateien bereit, um ein Basis-Image von Debian 13 für die Verwendung auf einem Proxmox-System zu erstellen.
Verwenden Sie es so, wie es ist, oder als Ausgangspunkt für ein stärker angepasstes Image.

* Das Basissystem wird mit `qemu-guest-agent` und `cloud-init` installiert.
* Die Installation wird über die Preseed-Datei `debian/http/ks.cfg` gesteuert.
* Das `root`-Passwort `packer` wird nur während des Builds verwendet. Am Ende wird das Root-Passwort gesperrt und der SSH-Root-Login per Passwort wieder deaktiviert.
* Legen Sie Benutzer, Passwörter und SSH-Schlüssel über `cloud-init` fest (Proxmox-Oberfläche oder z. B. Terraform), wenn Sie eine neue VM aus der Vorlage erstellen.

Dies wurde auf Proxmox 9.3.1 getestet.

## ⚙️ Einrichtung

Um dies zu verwenden, benötigen Sie:

* Ein funktionierendes [Proxmox](https://www.proxmox.com/de/)-System
* [Packer](https://packer.io). Dieses Projekt wurde mit Packer Version 1.16.3 getestet
* Die [Debian-ISO](https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/debian-13.8.0-amd64-netinst.iso), hochgeladen auf Ihr Proxmox-System

Am einfachsten bekommen Sie die ISO-Datei auf Ihr Proxmox-System über die Option „Download from URL“ des Speichers, den Sie für ISO-Dateien eingerichtet haben.

## 🔨 Ein Image erstellen

Erstellen Sie eine Datei `variables.pkrvars.hcl` und setzen Sie die Variablen. Als Ausgangspunkt können Sie `example_variables.pkrvars.hcl` verwenden.

> [!IMPORTANT]  
> Der Installer lädt die Preseed-Datei von einem kleinen HTTP-Server, den Packer auf Ihrem Rechner startet. Deaktivieren Sie die Firewall auf Ihrem System, solange der Packer-Build läuft.

### Verwendung des Makefiles

Führen Sie `make` aus, um die Vorlage zu erstellen.

### Variablen in dieser Vorlage

* `proxmox_url` - Eine Zeichenfolge in diesem Format: `https://0.0.0.0:8006/api2/json`
* `username` - Eine Zeichenfolge in diesem Format: `packer@pve!packer`
* `token` - Ihr geheimer Token als Zeichenfolge
* `node` - Name Ihres Knotens als Zeichenfolge
* `proxmox_storage_pool` - Name des Speicherpools als Zeichenfolge
* `vm_id` - Die ID der VM als Zeichenfolge

> [!NOTE]  
> Wenn Sie einen Proxmox-API-Token erstellen, setzen Sie „Privilege Separation“ auf Nein.

## 👀 Nach dem Erstellen des Images

Die Vorlage enthält bereits ein cloud-init-Laufwerk. Hinterlegen Sie dort Benutzer, Passwort und/oder SSH-Schlüssel, sonst können Sie sich nicht in neue VMs einloggen. Weitere Informationen finden Sie unter [Proxmox Wiki: Cloud-Init Support](https://pve.proxmox.com/wiki/Cloud-Init_Support).

### Eigene cloud-init-Konfiguration (optional)

Für mehr Kontrolle (mehrere Benutzer, Pakete, salt-minion, ...) können Sie eine eigene cloud-init-user-data-Datei verwenden.
Ein Beispiel liegt unter [`examples/cloud-init-user-data.yaml`](examples/cloud-init-user-data.yaml); die Verwendung ist oben in der Datei beschrieben.
Kurz: Kopieren Sie die Datei in einen Snippets-Speicher auf dem Proxmox-Host und binden Sie sie mit `qm set <vmid> --cicustom "user=local:snippets/user-data.yaml"` ein.
Dieselbe Datei kann auch mit Terraform verwendet werden.

> [!NOTE]  
> Mit einer eigenen user-data-Datei werden Benutzer, Passwort und SSH-Schlüssel aus dem cloud-init-Reiter von Proxmox ignoriert.

## 🤝 Danksagung

Vielen Dank an Dustin Rue, der Ähnliches für [CentOS/Rocky/Ubuntu](https://github.com/dustinrue/proxmox-packer) gebaut hat.
