# Oracle VirtualBox on OCI

Terraform template that provisions **VirtualBox 7.2** on Oracle Cloud Infrastructure (OCI). The instance runs **Oracle Linux 9** with a GNOME desktop, TigerVNC server, and Oracle VirtualBox, making it ready to import and run virtual machines from ISO images.

---

## Quick Start

### 1. Clone the Repository

The easiest way to do this is using **Oracle Cloud Shell**, which has Terraform installed by default.

```bash
git clone <repo>
cd oracle_virtual_box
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
ssh opc@<public-ip>
```

> **Note:** Initial setup can take **10–30 minutes** on first boot.

To monitor progress:

```bash
ssh opc@<public-ip> "sudo tail -f /var/log/vbox-setup.log"
```

---

#### VNC (After Setup Completes)

```bash
# Reboot to start GUI and VNC server
ssh opc@<public-ip> "sudo reboot"

# Get VNC connection string
terraform output vnc_connection  # <public-ip>:5901
```

Connect using a VNC client such as **TigerVNC Viewer** or **RealVNC**.

---

### 5. Using VirtualBox

1. Connect via VNC to `<public-ip>:5901` using your `vnc_password`.
2. Open **Oracle VirtualBox Manager** from the GNOME Applications menu.
3. Click **New** to create a virtual machine and attach your ISO image.
4. Install the **VirtualBox Extension Pack**
5. Configure a cloud profile:
  * See [VirtualBox OCI Integration Guide](https://blogs.oracle.com/virtualization/setting-up-oracle-virtualbox-integration-with-oracle-cloud-infrastructure-using-a-cloud-profile)

---

## Notes

* Ensure your OCI networking allows SSH (port 22) and VNC (port 5901)
* First boot setup time depends on instance shape and network speed
* Use a strong VNC password (6–8 characters required by VNC protocol)
