# Importing ISO Images into OCI

On-premises environments often rely on ISO images to create virtual machines. Cloud providers take a different approach, typically relying on prebuilt images. But what if the image you need is not available?

One option is to provision [VirtualBox](https://www.virtualbox.org/) on Oracle Cloud Infrastructure (OCI). VirtualBox is a community effort backed by Oracle. This repository provides a Terraform template to deploy an instance running **Oracle Linux 9** with a GNOME desktop, TigerVNC server, and Oracle VirtualBox, making it ready to import and run virtual machines from ISO images. 

---

## Quick Start

### 1. Clone the Repository

The easiest way to do this is using **Oracle Cloud Shell**, which has Terraform installed by default. 

```bash
git clone https://github.com/codebypatrickleung/OracleVirtualBox.git
cd OracleVirtualBox
```

---

### 2. Create Your Variables File

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and fill in the required values:

| Variable           | Description                                               |
| ------------------ | --------------------------------------------------------- |
| `compartment_ocid` | OCID of the compartment to deploy into                    |
| `ssh_public_key`   | Contents of your SSH public key (`cat ~/.ssh/id_rsa.pub`) |
| `vnc_password`     | Password for the VNC session (6–8 characters)             |

---

### 3. Initialize and Apply Terraform

```bash
terraform init
terraform plan
terraform apply
```

---

### 4. Connect to the Instance

#### SSH (Verify Instance Status)

```bash
# Get the SSH command
terraform output ssh_command

# Connect
ssh -i <private-ssh-key> opc@<public-ip>
```

> **Note:** Initial setup can take **10–30 minutes** on first boot.

To monitor progress:

```bash
ssh -i <private-ssh-key> opc@<public-ip>
tail -f /var/log/vbox-setup.log
```

---

#### VNC (After Setup Completes)

```bash
# Reboot to start GUI and VNC server
ssh -i <private-ssh-key> opc@<public-ip> "sudo reboot"

# Get VNC connection string
terraform output vnc_connection  # <public-ip>:5901
```

Connect using a VNC client such as **TigerVNC Viewer** or **RealVNC**.

---

### 5. Using VirtualBox

1. Connect via VNC to `<public-ip>:5901` using your `vnc_password`.

The GNOME desktop:

![Oracle Linux 9](./img/ol9.png)

2. Download the ISO image.

By default, Firefox is installed. Use it to download your ISO image. For example, you can use the [Windows 11 Disk Image (ISO) for x64 devices](https://www.microsoft.com/en-gb/software-download/windows11). This process works with other ISO images as well.

![Windows 11 Image](./img/windows11.png)

3. Open **Oracle VirtualBox Manager** from the GNOME Applications menu.

![VirtualBox](./img/vbox.png)

4. Add the **VirtualBox Extension Pack**

The VirtualBox Extension Pack includes OCI integration, which makes it easier to move images into OCI. You can also do this manually via Object Storage and custom image import, but this guide uses the extension.

Download and install the Extension Pack:

```bash
EXTPACK_FILE="/tmp/Oracle_VirtualBox_Extension_Pack-7.2.8.vbox-extpack"
curl -fsSL -o "$EXTPACK_FILE" https://download.virtualbox.org/virtualbox/7.2.8/Oracle_VirtualBox_Extension_Pack-7.2.8.vbox-extpack
printf 'y\n' | VBoxManage extpack install --replace "$EXTPACK_FILE"
```

Then restart VirtualBox Manager and confirm it is installed.

![Extension Pack](./img/ext-pack.png)

---

### 6. Configure a Cloud Profile

See the [VirtualBox OCI Integration Guide](https://blogs.oracle.com/virtualization/setting-up-oracle-virtualbox-integration-with-oracle-cloud-infrastructure-using-a-cloud-profile).

You should see something like this once configured:

![Cloud Profile](./img/cloud-profile.png)

---

### 7. Create a Virtual Machine

1. Click **New** to create a virtual machine and attach your ISO image.

Select the downloaded ISO image and enable **unattended installation**.

![Create VM 1](./img/create-vm-1.png)

2. Enter a username and password. Enable **Install Guest Additions** (recommended for features like shared folders).

![Create VM 2](./img/create-vm-2.png)

3. Allocate at least 2 CPU cores and sufficient memory. Ensure **EFI** is selected for Windows 11.

![Create VM 3](./img/create-vm-3.png)

4. Create a new virtual hard disk in **VDI** format.

![Create VM 4](./img/create-vm-4.png)

5. Start the installation.

![Create VM 5](./img/create-vm-5.png)

---

### 8. Post-Installation Steps

Once installation is complete, perform the following:

* If using a Windows ISO:

  * [Download the Oracle VirtIO drivers](https://docs.oracle.com/en/operating-systems/oracle-linux/kvm-virtio/kvm-virtio-DownloadingtheOracleVirtIODriversforMicrosoftWindows.html)
  * [Install the drivers and restart the VM](https://docs.oracle.com/en/operating-systems/oracle-linux/kvm-virtio/kvm-virtio-InstallingtheOracleVirtIODriversforMicrosoftWindows.html)

Most Linux distributions already include VirtIO drivers, but it’s good to verify.

---

### 9. Configure Shared Folders

This is an optional step. If your VM does not have network access, you can use shared folders to transfer files such as the VirtIO drivers.

1. Enable shared folders in VirtualBox.

![Shared Folder 1](./img/shared-folder-1.png)

2. For example, share the **Downloads** folder to access the VirtIO drivers.

![Shared Folder 2](./img/shared-folder-2.png)

3. Ensure network devices are enabled.

![Shared Folder 3](./img/shared-folder-3.png)

4. The `\\VBOXSVR` share should now appear. Reboot the VM.

![Shared Folder 4](./img/shared-folder-4.png)

5. Access shared files via `\\VBOXSVR`.

![Shared Folder 5](./img/shared-folder-5.png)

6. Install the VirtIO drivers.

![Shared Folder 6](./img/shared-folder-6.png)

7. Reboot after installation.

![Shared Folder 7](./img/shared-folder-7.png)

8. Verify installation in the application list.

![Shared Folder 8](./img/shared-folder-8.png)

---

### 10. Final Configuration

* Enable Remote Desktop (this is for Windows only; not required for Linux).

![Remote Desktop](./img/remote-desktop.png)

* Shut down the VM.
* Disable **Secure Boot** and **TPM** (required for OCI compatibility).

![Disable TPM and Secure Boot](./img/secureboot-tpm.png)

* Verify VM details.

![VM Details](./img/vm-details.png)

---

### 11. Export to OCI

1. Go to **Machine → Export to OCI**.

![Export 1](./img/export-1.png)

2. Select the VM.

![Export 2](./img/export-2.png)

3. Select **"Do not ask me again; leave as a custom image for future use."**

![Export 3](./img/export-3.png)

4. Configure the image settings. Select the bucket and paravirtualization.

![Export 4](./img/export-4.png)

5. You should see a **"Writing appliance"** popup.

![Export 5](./img/export-5.png)

This process may take some time.

---

### 12. Complete in OCI Console

Once completed, continue in the OCI Console.

The image will be uploaded to your Object Storage bucket.

![Console 1](./img/console-1.png)

A custom image will appear under **Custom Images**.

![Console 2](./img/console-2.png)

By default, the image uses BIOS. For Windows 11, switch to UEFI by editing the image capabilities and unchecking BIOS.

![Console 3](./img/console-3.png)

Then proceed to create the instance.

![Console 4](./img/console-4.png)

Once the VM is up and running, log in via Remote Desktop.

![VM](./img/vm.png)


