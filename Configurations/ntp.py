from getpass import getpass
from netmiko import ConnectHandler

def connect_device(host, username):
    return {
        "device_type": "cisco_ios",
        "host": host,        
        "username": username,           
        "password": getpass("SSH Password: "),
    }

def set_clock(device):
    try: 
        with ConnectHandler(**device) as net_connect:
           commands = [
                "clock timezone CST -6",
                "clock summer-time CDT recurring"
            ]
            net_connect.send_config_set(commands)
            net_connect.save_config()
    except Exception as e:
        print(f"An error has occurred: {e}")

def ntp_server(device, address):
    try:
        with ConnectHandler(**device) as net_connect:
            for ip in ntp_address:
                command = f"ntp server {ip}"
                net_connect.send_config_set(commands)
                net_connect.save_config()                            
    except Exception as e:
        print(f"An error has occurred: {e}")
    
def ntp_acl(device, address, acl):
    try: 
        with ConnectHandler(**device) as net_connect:
            
        for ip in ntp_address:
            command = f"access-list {acl} permit {ip}"
            net_connect.send_config_set(command)
            net_connect.save_config()
    except Exception as e:
        print(f"An error has occurred: {e}")

def apply_acl(device, acl):
    try: 
        with ConnectHandler(**device) as net_connect:
            command = f"ntp access-group serve-only {acl}"
            net_connect.send_config_set(commands)
            net_connect.save_config()
    except Exception as e:
        print(f"An error has occurred: {e}")

def main():

    device = input("IP Address: ")
    uid = input("Username: ")

    switch = connect_device(device, uid)
    ntp_addresses = ["198.12.95.197", "144.202.0.197", "143.42.229.154"]
    acl = 20
    
    ntp_server(switch, ntp_addresses)
    ntp_acl(switch, ntp_addresses, acl)
    apply_acl(switch, acl)

if __name__ == "__main__":
    main(
