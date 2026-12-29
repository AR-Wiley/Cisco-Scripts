from getpass import getpass
from netmiko import ConnectHandler


def connect_device(host, username):
    return {
        "device_type": "cisco_ios",
        "host": host,        
        "username": username,           
        "password": getpass("SSH Password: "),
    }

def ntp_server(device):
    ntp_addresses = ["xx.xx.xx.xx", "xx.xx.xx.xx", "xx.xx.xx.xx"]
    
    try:
        with ConnectHandler(**device) as net_connect:
            
            for ip in ntp_addresses:
                command = f"ntp server {ip}"
                output = net_connect.send_config_set(command)
                print(output)
            
            net_connect.save_config()
            
    except Exception as e:
        print(f"An error has occurred: {e}")

def main():

    device = input("IP Address: ")
    uid = input("Username: ")

    switch = connect_device(device, uid)
    ntp_server(switch)


if __name__ == "__main__":
    main()
