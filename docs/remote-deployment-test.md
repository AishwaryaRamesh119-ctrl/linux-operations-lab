# Remote deployment test

## Setup
- Control node: web01, 192.168.50.11
- Control node: web02, 192.168.50.12
- Connection: SSH with a dedicated Ansible key 
- Administrator access: sudo with a password prompt 
- Inventory: ansible/inventory-remote.yml
- Entry point: ansible/site.yml

## Verified results
- Ansible ping returned pong from web02
- The inspection playbook identified web02 and RHEL 10.3.
- Remote sudo returned root.
- Applied the webserver and backup playbooks to web02.
- Direction verification confirmed:
    - hostname: web02
    - Apache: active
    - backup timer: enabled and active
    - local HTTP response: 200 OK

## Scope
RHEL installation, registration, SSH access, and private networking 
were prepared seperately before running Ansible.
External HTTP access was verified from Windows and web01.
The backup service ran successfully on web02.
Its archive was extracted into a seperate directory.
The restored page matched the live page using cmp and contained
the heading "web02 is online".
The webpage now uses an Ansible template to display the target hostname.
Verified web02 returned a page containing "web02 is online"
