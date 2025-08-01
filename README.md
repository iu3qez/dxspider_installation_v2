# DXSpider Installation Script

This script is designed to install and configure a **DXSpider Cluster** using the **MOJO repository** efficiently and in just a few minutes.

## 🐳 **NEW: Docker Support Available!**

We now provide a complete Docker setup for DXSpider Mojo! See the [Docker Quick Start](#docker-quick-start) section below for container-based installation.

## Key Features
- **Quick and Easy Installation**: Automates the setup process, allowing a functional DXSpider cluster to be deployed in minimal time.
- **Wide OS Compatibility**: Tested and verified to work on numerous Linux distributions (details below).
- **Minimal User Interaction**: Handles complex configurations with simple steps and prompts.
- **🆕 Docker Support**: Run DXSpider in containers with volume persistence and web interface.

---

## Docker Quick Start

### Prerequisites
- Docker and Docker Compose installed
- Basic knowledge of Docker containers

### Quick Setup
```bash
# Clone the repository
git clone https://github.com/glaukos78/dxspider_installation_v2.git
cd dxspider_installation_v2

# Quick setup with interactive script
./docker-setup.sh

# Or choose your preferred image:
docker compose up -d                                    # Standard Ubuntu
docker compose -f docker-compose.perl.yml up -d        # Perl optimized (faster)
docker compose -f docker-compose.alpine.yml up -d      # Alpine (lightweight)
docker compose -f docker-compose.mariadb.yml up -d     # With MariaDB
```

### Access Your Cluster
- **Telnet**: `telnet localhost 7300` (user: your callsign, password: see .env file)
- **Web Interface**: `http://localhost:8080`
- **Console**: `docker compose exec dxspider dx`

⚠️ **Security Note**: Change the default password in `.env` file (SYSOP_PASSWORD) before production use!

For complete Docker documentation, see [README-Docker.md](README-Docker.md).

---

## Installation Steps for DXSpider

Follow the steps below to install DXSpider using the provided script. Ensure you are logged in as the **root user** or have appropriate privileges.

### 1. Download the Installation Script
Use `wget` to download the script from the GitHub repository:

```bash
wget https://github.com/glaukos78/dxspider_installation_v2/archive/refs/heads/main.zip -O dxspider_installation.zip
```

---

### 2. Verify Root Privileges
Ensure you are running as the root user before proceeding. You can check this with:

```bash
whoami
```

If the output is not `root`, switch to the root user or use `sudo` where necessary.

---

### 3. Uncompress and Set Permissions
Unzip the downloaded file, navigate to the extracted directory, and set the appropriate permissions for the installation script:

```bash
unzip dxspider_installation.zip
cd dxspider_installation_v2-main/
chmod a+x install_dxspider.sh
```

---

### 4. Run the Installation Script
Execute the installation script and follow the on-screen prompts to complete the setup:

```bash
./install_dxspider.sh
```

By following these steps, DXSpider will be installed on your system. If you encounter any errors, ensure all dependencies are met and permissions are correctly set.

---

## Supported Operating Systems

The installation script has been tested and verified to work on the following Linux distributions:

### CentOS
- CentOS Linux 8 (Core)

### Rocky Linux
- Rocky Linux 8.5 (Green Obsidian)
- Rocky Linux 9.4 (Blue Onyx)

### AlmaLinux
- AlmaLinux 9.4 (Seafoam Ocelot)

### Raspbian (Debian-based)
- Raspbian GNU/Linux 9 (stretch)
- Raspbian GNU/Linux 10 (buster)
- Raspbian GNU/Linux 11 (bullseye)
- Raspbian GNU/Linux 12 (bookworm)

### Debian
- Debian GNU/Linux 9 (stretch)
- Debian GNU/Linux 10 (buster)
- Debian GNU/Linux 11 (bullseye)
- Debian GNU/Linux 12 (bookworm)

### Ubuntu
- Ubuntu 22.04 LTS
- Ubuntu 22.04.1 LTS
- Ubuntu 22.04.2 LTS
- Ubuntu 22.04.3 LTS
- Ubuntu 22.04.4 LTS
- Ubuntu 24.04 LTS
- Ubuntu 24.04.1 LTS
- Ubuntu 24.04.2 LTS
- Ubuntu 25.04

### Fedora
- Fedora Linux 40 (Server Edition)
- Fedora Linux 40 (Workstation Edition)
- Fedora Linux 41 (Server Edition)
- Fedora Linux 41 (Workstation Edition)

### Linux Mint
- Linux Mint 21.1

---

## Notes
- Ensure you are using one of the above operating systems for compatibility with the script.
- If your distribution is not listed, the script might still work, but functionality has not been officially confirmed.

---

## License
This project is licensed under the terms of the MIT License. See the [LICENSE](LICENSE) file for details.

---

### Author
Developed by **SV5FRI**.

For issues or contributions, feel free to open a GitHub issue or submit a pull request.

---
