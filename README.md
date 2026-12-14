## Setting up virtual machine

# Retrieving debian ISO file
Get debian "bookworm" LTS (12.15.0) from
https://cdimage.debian.org/mirror/cdimage/archive/12.15.0/amd64/iso-cd/debian-12.15.0-amd64-netinst.iso

# Creating VM
Open Oracle VirtualBox and click "Add new".
Indicate the path to the ISO-file downloaded before and choose "Unattented installation".
Provide a username and password for the debian user account.

## Pre-installation

# Add user to sudoers

Switch to root:
```bash
  su
  nano /etc/sudoers
```
Add the following line:
username     ALL=(ALL:ALL)

# Remove old docker packages (extra pre-caution) 
```bash
  sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-doc docker-buildx podman-docker containerd runc | cut -f1)
```
Should report:
```
  dpkg: no packages found matching...
```

## Set up Docker's apt repository

Open https://docs.docker.com/engine/install/debian/#install-using-the-repository
or follow this guide:

# Add Docker's official GPG key:
```bash
sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
```

# Add the repository to Apt sources:
```bash
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
```

## Install the Docker packages

# Install a specific version of Docker Engine
```bash
VERSION_STRING=5:29.10.1-1~debian.12~bookworm
sudo apt install docker-ce=$VERSION_STRING docker-ce-cli=$VERSION_STRING containerd.io docker-buildx-plugin docker-compose-plugin
```

# Verify that Docker is running:
```bash
sudo systemctl status docker
```

# If docker is reported as inactive, start it with
```bash
sudo systemctl start docker
```

# Run the hello-world image
```bash
sudo docker run hello-world
```

## Post-installation

# Configure docker to start on boot with systemd
```bash
sudo systemctl enable docker.service
sudo systemctl enable containerd.service
```

# Manage Docker as a non-root user
```bash
sudo groupadd docker
sudo usermod -aG docker $USER
```
Restart the virtual machine

# test if you can connect to maridb database
# sudo docker exec -it mariadb mariadb --user tblaase -proot
# SHOW DATABASES;
# USE wordpress;
# SHOW TABLES
