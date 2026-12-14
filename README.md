*This project has been created as part of the 42 curriculum by bstorck.*
# 42 Inception

## Description

### Virtual Machines vs Docker

### Secrets vs Environment Variables

### Docker Network vs Host Network

### Docker Volumes vs Bind Mounts

## Instructions

### Setting up virtual machine

#### Retrieving the debian ISO file
Get debian 'bookworm' LTS (12.15.0) from
https://cdimage.debian.org/mirror/cdimage/archive/12.15.0/amd64/iso-cd/debian-12.15.0-amd64-netinst.iso

#### Creating a VM
- Open Oracle VirtualBox and click "New".
- Choose a name for your virtual machine, e.g. 'inception', and a folder to store the vm's data; prefer a external drive over sgoinfre.
- Indicate the path to the ISO-file downloaded before. Keep "Skip Unattented Installation" unchecked.
- Provide a username and password for the debian user account.
- Set Base Memory to 8192 MB and the number of CPU cores to 4. 20 GB should suffice for the virtual hard disk. Do not pre-allocate.
- Click finish and go make same tea.

### Pre-installation

#### Add user to sudoers
Switch to root:
```bash
  su
  nano /etc/sudoers
```
Add the following line:
username     ALL=(ALL:ALL)

#### Remove old docker packages (extra pre-caution) 
```bash
  sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-doc docker-buildx podman-docker containerd runc | cut -f1)
```
Should report:
```
  dpkg: no packages found matching...
```

### Set up Docker's apt repository

Open https://docs.docker.com/engine/install/debian/#install-using-the-repository
or follow this guide:

#### Add Docker's official GPG key:
```bash
  sudo apt update
  sudo apt install ca-certificates curl
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc
```

#### Add the repository to Apt sources:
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

### Install the Docker packages

#### Install a specific version of Docker Engine
```bash
  VERSION_STRING=5:29.10.1-1~debian.12~bookworm
  sudo apt install docker-ce=$VERSION_STRING docker-ce-cli=$VERSION_STRING containerd.io docker-buildx-plugin docker-compose-plugin
```

#### Verify that Docker is running:
```bash
  sudo systemctl status docker
```

#### If docker is reported as inactive, start it with
```bash
  sudo systemctl start docker
```

#### Run the hello-world image
```bash
  sudo docker run hello-world
```

### Post-installation

#### Configure docker to start on boot with systemd
```bash
  sudo systemctl enable docker.service
  sudo systemctl enable containerd.service
```

#### Manage Docker as a non-root user
```bash
  sudo groupadd docker
  sudo usermod -aG docker $USER
```

### Building the docker images for inception

#### Preparation
- Restart the virtual machine

- Add your domain to the vm's hostfile:
```bash
  echo "127.0.0.1 bstorck.42.fr" | sudo tee -a /etc/hosts
```

- Install git:
```bash
  sudo apt-get update
  sudo apt-get upgrade
  sudo apt-get install git
```

- Retrieve the project's files either from the vogsphere or from github:
```bash
  git clone https://github.com/benstor214/spinning_top.git spinning_top
```
- Enter the repository:
```bash
  cd spinning_top
```

- Add a /secrets/ directory:
```bash
  mkdir secrets
```

- Add Docker secrets:
```bash
  echo "inception" > secrets/db_password.txt
  echo "inception" > secrets/db_root_password.txt
  echo "inception" > secrets/wp_admin_password.txt
  echo "inception" > secrets/wp_user_password.txt
```
with:
- 'db_password.txt' being the secret for MariaDB's user
- 'db_root_password.txt' being the secret for MariaDB's admin
- 'wp_admin_password.txt' being the secret for WordPress' admin
- 'wp_user_password.txt' being the secret for WordPress' user

- Duplicate srcs/env.example and rename the copy to '.env'
- Replace 'IntraUser' with 'bstorck' under '# Login' and under '# Domain'
- Append 'bstorck' to 'MYSQL\_USER= and to 'WP_USER='
- Append 'superuser' to 'WP\_ADMIN_USER='

- Finally, build the Docker images:
```bash
  make
```

### Usage

#### Makefile cheat sheet
- make all:		alias of 'make up'
- make up:		reads docker-compose yaml file, builds or pulls the images it needs, creates the networks and volumes, and starts the containers
- make down:	stops and removes the containers and networks that 'make up' created
- make clean	alias of 'make down' appendend with '--volumes' flag to also remove the named volumes
- make fclean	'make clean' followed by 'docker system prune -af' which deletes all unused docker data without asking for confirmation
- make re		'make fclean' followed by 'make all'
- make list		shows the images stored on the virtual machine

#### Connect to maridb database
```bash
  sudo docker exec -it mariadb mariadb -uroot -pinception
  SHOW DATABASES;
  USE wordpress;
  SHOW TABLES;
```

## Resources
- https://www.debian.org/CD/netinst
- https://docker-curriculum.com
- https://docs.docker.com
- https://www.matthewsetter.com/basic-docker-compose-debugging
- https://www.youtube.com/watch?v=DQdB7wFEygo
- https://www.php.net
- https://make.wordpress.org/cli/handbook/guides/installing
- https://stackoverflow.com/a/10176685
- https://iris.cnr.it/retrieve87191988-1f2e-45bc-b3d5-8b98bc2000d5prod_480996-doc_197666.pdf
