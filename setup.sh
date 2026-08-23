#!/bin/bash
set -e  # Exit immediately if a command exits with a non-zero status

echo "Starting ............................"
cd ~

########################################################
# Update System
########################################################
echo ""
echo ""
echo "=========================================="
echo "Updating system..."
echo "=========================================="
sudo apt update && sudo apt upgrade -y

########################################################
# Browser Setup (Edge, Chrome, Remove Firefox)
########################################################

# Microsoft Edge
echo ""
echo ""
echo "=========================================="
echo "Installing Microsoft Edge..."
echo "=========================================="

if command -v microsoft-edge-stable &> /dev/null; then
    echo "[Skip] Microsoft Edge already installed: $(microsoft-edge-stable --version)"
else
    sudo apt install -y software-properties-common apt-transport-https wget gpg
    wget -q https://packages.microsoft.com/keys/microsoft.asc -O- | sudo gpg --dearmor -o /usr/share/keyrings/microsoft.gpg
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/edge stable main" | sudo tee /etc/apt/sources.list.d/microsoft-edge.list
    sudo apt update
    sudo apt install -y microsoft-edge-stable
    microsoft-edge-stable --version
    echo "[Success] Microsoft Edge installed successfully."
fi

# Google Chrome
echo ""
echo ""
echo "=========================================="
echo "Installing Google Chrome..."
echo "=========================================="

if command -v google-chrome &> /dev/null; then
    echo "[Skip] Google Chrome already installed: $(google-chrome --version)"
else
    wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
    sudo apt install -y ./google-chrome-stable_current_amd64.deb
    rm google-chrome-stable_current_amd64.deb
    google-chrome --version
    echo "[Success] Google Chrome installed successfully."
fi

# Remove Firefox
echo ""
echo ""
echo "=========================================="
echo "Removing Firefox..."
echo "=========================================="

if command -v firefox &> /dev/null || snap list | grep firefox &> /dev/null; then
    if command -v snap &> /dev/null; then
        sudo snap remove firefox || echo "Firefox Snap not found."
    fi
    rm -rf ~/.mozilla ~/.cache/mozilla
    echo "[Success] Firefox removed successfully."
else
    echo "[Skip] Firefox not installed."
fi

########################################################
# Developer Tools Installation
########################################################

# Visual Studio Code
echo ""
echo ""
echo "=========================================="
echo "Installing Visual Studio Code..."
echo "=========================================="

if command -v code &> /dev/null; then
    echo "[Skip] VSCode already installed: $(code --version)"
else
    wget -qO- https://packages.microsoft.com/keys/microsoft.asc | sudo gpg --dearmor -o /usr/share/keyrings/vscode.gpg
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/vscode.gpg] https://packages.microsoft.com/repos/code stable main" | sudo tee /etc/apt/sources.list.d/vscode.list
    sudo apt update
    sudo apt install -y code
    code --version
    echo "[Success] VSCode installed successfully."
fi

# LaTeX and VSCode LaTeX Workshop
echo ""
echo ""
echo "=========================================="
echo "Installing LaTeX tools and VSCode extension..."
echo "=========================================="

if command -v latexmk &> /dev/null \
    && command -v pdflatex &> /dev/null \
    && kpsewhich fontawesome5.sty &> /dev/null; then
    echo "[Skip] LaTeX tools and Font Awesome package are already installed."
else
    sudo apt install -y latexmk texlive-latex-extra texlive-fonts-extra
    latexmk --version | head -n 1
    pdflatex --version | head -n 1
    echo "[Success] LaTeX tools and common packages installed successfully."
fi

if code --list-extensions | grep -Fxq "james-yu.latex-workshop"; then
    echo "[Skip] VSCode LaTeX Workshop extension is already installed."
else
    code --install-extension james-yu.latex-workshop
    echo "[Success] VSCode LaTeX Workshop extension installed successfully."
fi

# Git
echo ""
echo ""
echo "=========================================="
echo "Installing Git..."
echo "=========================================="

if command -v git &> /dev/null; then
    echo "[Skip] Git already installed: $(git --version)"
else
    sudo apt install -y git
    git --version
    echo "[Success] Git installed successfully."
fi

# Docker
echo ""
echo ""
echo "=========================================="
echo "Installing Docker..."
echo "=========================================="

if command -v docker &> /dev/null; then
    echo "[Skip] Docker already installed: $(docker --version)"
else
    sudo apt install -y ca-certificates curl gnupg lsb-release
    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
      https://download.docker.com/linux/ubuntu \
      $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
      sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    sudo apt update
    sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    docker --version
    sudo usermod -aG docker $USER
    echo "[Success] Docker installed successfully. You may need to log out and back in."
fi

# C++ (G++)
echo ""
echo ""
echo "=========================================="
echo "Installing C++ (G++)..."
echo "=========================================="

if command -v g++ &> /dev/null; then
    echo "[Skip] C++ (G++) already installed: $(g++ --version | head -n 1)"
else
    sudo apt install -y g++ build-essential
    g++ --version
    echo "[Success] C++ (G++) installed successfully."
fi

########################################################
# Python Installation (Latest Only)
########################################################
echo ""
echo ""
echo "=========================================="
echo "Installing Latest Python 3.13"
echo "=========================================="

if command -v python3.13 &> /dev/null; then
    echo "[Skip] Python 3.13 already installed: $(python3.13 --version)"
else
    sudo apt install -y build-essential zlib1g-dev libncurses5-dev libgdbm-dev libnss3-dev \
    libssl-dev libreadline-dev libffi-dev libsqlite3-dev curl
    cd /tmp
    curl -O https://www.python.org/ftp/python/3.13.0/Python-3.13.0.tgz
    tar -xf Python-3.13.0.tgz
    cd Python-3.13.0
    ./configure --enable-optimizations
    make -j$(nproc)
    sudo make altinstall
    python3.13 --version
    cd ~
    # Cleanup as root to avoid permission issues
    sudo rm -rf /tmp/Python-3.13.0*
    echo "[Success] Python 3.13 installed successfully."
fi

########################################################
# PostgreSQL Installation
########################################################
echo ""
echo ""
echo "=========================================="
echo "Installing PostgreSQL..."
echo "=========================================="

if command -v psql &> /dev/null; then
    echo "[Skip] PostgreSQL already installed: $(psql --version)"
else
    sudo apt install -y postgresql postgresql-contrib
    sudo systemctl enable postgresql
    sudo systemctl start postgresql
    psql --version
    echo "[Success] PostgreSQL installed and running."
fi

########################################################
# Postman Installation
########################################################
echo ""
echo ""
echo "=========================================="
echo "Installing Postman..."
echo "=========================================="

if command -v postman &> /dev/null || snap list | grep postman &> /dev/null; then
    echo "[Skip] Postman already installed."
else
    sudo snap install postman
    echo "[Success] Postman installed successfully."
fi

########################################################
# End
########################################################
echo ""
echo ""
echo "#######################################################################"
echo "All Setup Completed Successfully!"
echo "Please reboot or log out and back in."
echo "#######################################################################"
