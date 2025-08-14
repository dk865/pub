#!/bin/bash
set -e

echo "=== Updating system ==="
sudo apt update && sudo apt upgrade -y

echo "=== Installing build dependencies ==="
sudo apt install -y git build-essential cmake python3 \
    libx11-dev libxext-dev libgl1-mesa-dev libasound2-dev \
    libpulse-dev libvulkan-dev libpng-dev libjpeg-dev libgmp-dev \
    libmpg123-dev libopenal-dev libudev-dev libusb-1.0-0-dev \
    libgtk-3-dev libncurses-dev libtinfo5

echo "=== Adding i386 architecture for Wine ==="
sudo dpkg --add-architecture i386
sudo apt update

echo "=== Installing Wine 32-bit and 64-bit ==="
sudo apt install -y wine wine32 wine64

echo "=== Cloning and building Box86 ==="
cd ~
git clone https://github.com/ptitSeb/box86
cd box86
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=RelWithDebInfo
make -j$(nproc)
sudo make install

echo "=== Cloning and building Box64 ==="
cd ~
git clone https://github.com/ptitSeb/box64
cd box64
mkdir build && cd build
cmake .. -DCMAKE_BUILD_TYPE=RelWithDebInfo
make -j$(nproc)
sudo make install

echo "=== Setting up environment variables ==="
cat << 'EOF' >> ~/.bashrc

# Box86/Box64 + Wine integration
export BOX86_PATH="$HOME/.wine/drive_c/Program Files"
export BOX64_PATH="$HOME/.wine/drive_c/Program Files"
export BOX86_LD_LIBRARY_PATH="$HOME/.wine/drive_c/windows/system32"
export BOX64_LD_LIBRARY_PATH="$HOME/.wine/drive_c/windows/system32"
EOF

echo "=== Installation complete ==="
echo "To apply environment variables now, run: source ~/.bashrc"
echo "You can now run Windows programs like this:"
echo "  box86 wine your_program.exe"
echo "  box64 wine64 your_program.exe"
