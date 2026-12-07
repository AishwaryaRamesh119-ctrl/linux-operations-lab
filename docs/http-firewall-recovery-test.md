# Network HTTP failure detection and firewall recovery

Test date: December 6, 2026
Control node: web01
Target: web02 at 192.168.50.12

## Observed results
1. Ran check-http-remote.yml from web01.
   The request to web02 failed with status -1 and:
   No route to host.
   Recap: ok=1, changed=0, unreachable=0, failed=1.

2. Ran webserver.yml against the remote inventory.
   SSH access succeeded.
   Apache installation, webpage, and service tasks reported no changes.
   Only "Allow HTTP through the public zone" reported changed.
   The local HTTP verification passed.
   Recap: ok=8, changed=1, unreachable=0, failed=0.

3. Reran check-http-remote.yml.
   HTTP 200 and the expected web02 heading were verified.
   Recap: ok=3, changed=0, unreachable=0, failed=0.

## Conclusion
The network check detected unavailable HTTP access.
Ansible corrected the HTTP firewall configuration, after which
the same network check passed.

## Scope
The initial error alone does not establish its cause.
The firewall-task change and successful subsequent request support
the firewall diagnosis.
A pre-recovery local curl result was not captured in this record.
All checks and recovery actions were initiated manually.
This test does not demonstrate continuous monitoring or automatic repair.
