# HTTP check from the control node

Test date: December 6, 2026
Request source: web01
Target: web02 at http://192.168.50.12/

## Method
Ran from web01:
ansible-playbook -i ansible/inventory-remote.ini ansible/check-http-remote.yml

The HTTP task delegates execution to localhost, which is web01.
It requests web02's private address and checks for HTTP 200.
A separate assertion checks for the heading "web02 is online".

## Observed result
ok=3, changed=0, unreachable=0, failed=0.

## Scope
This verifies HTTP access from web01 to web02 across the private network.
It does not verify Windows port forwarding or public internet access.
It does not require SSH access to web02.
The expected page heading assumes the inventory name matches the hostname.
No configuration changes were made.
