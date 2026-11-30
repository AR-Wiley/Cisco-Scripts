set -euo pipefail

dir="/var/log/SysAdmin-Logs"
update_file="$dir/update.log"
install_file="$dir/install.log"
files=("$update_file" "$install_file")

timestamp=$(date +"%Y-%m-%d")

updates=("apt-get update" "apt-get upgrade -y" "apt-get dist-upgrade -y" "apt-get clean" "apt-get autoremove -y")
dependencies=("python3" "python3-pip" "python3-venv" "build-essential" "libssl-dev" "libffi-dev")

function Validate_Root {
        if [[ "$EUID" -ne 0 ]]; then
                echo "You must be root to run this script..."
                exit 1
        fi
}

function Validate_LogPath {
        local dir="$1"
        if [ ! -d "$dir" ]; then
                echo "Creating directory $dir"
                mkdir -v "$dir"
        fi
}

function Validate_LogFiles {
        local -n lst="$1"
        for i in "${lst[@]}"; do
            if [ ! -e "$i" ]; then
                echo "Creating file: '$i'"
                touch "$i"
			fi
		done
}

function System_Update {
		local -n update="$1"
        for i in "${update[@]}"; do
                if ! bash -c "$i"; then
                        echo "$timestamp --Update '$i': Failed to install." >> "$update_file"
                        exit 1
                fi
        done
        echo "$timestamp --Update '$i' Completed" >> "$update_file"
}

function Validate_Pip {
        if command -v pip >/dev/null 2>&1; then
                echo "Pip is installed"
                pip --version
        else
                echo "Installing Pip"
                if ! apt-get install -y python3-pip; then
                        echo "$timestamp --Pip installation failed" >> $install_file
                        exit 1
                fi
                echo "$timestamp --Pip has been installed" >> $install_file
                pip --version
        fi
}

function Install_Dependencies {
        local -n dependent="$1"
        for i in "${dependent[@]}"; do
                if ! apt-get install -y "$i"; then
                        echo "$timestamp --'$i': Failed to install" >> $install_file
                        exit 1
                else
                        echo "'$i' Dependency all ready installed" >> $install_file
                fi
        done
        echo "$timestamp --'$i' Installation Complete" >> $install_file
}

function main() {

    Validate_Root
    Validate_LogPath "$dir"
    Validate_LogFiles files
    System_Update updates
    Validate_Pip
    Install_Dependencies dependencies

    if python3 -c "import netmiko" >/dev/null 2>&1; then 
        echo "Netmiko is installed"
        python3 -c "import netmiko; print(netmiko.__version__)"
    else
        echo "Installing Netmiko"
        if ! pip install netmiko; then
            echo "$timestamp --Netmiko installation failed" >> $install_file
            exit 1
        fi
            echo "$timestamp --Netmiko has been installed" >> $install_file
            python3 -c "import netmiko; print(netmiko.__version__)"
        fi

}

main "$@"
