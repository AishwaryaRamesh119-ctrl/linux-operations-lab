# Apache recovery and idempotence test

## Environment
- Managed host: web01, running RHEL 10.3
- Ansible Core: 2.16.19
- Connection: local
- Playbook: ansible/webserver.yml

## Procedure and observed results
1. Stopped Apache using sudo systemctl stop httpd.
2. Confirmed the service was inactive.
3. Confirmed curl could not connect to HTTP port 80.
4. Ran the webserver playbook.
   - Apache service task reported changed.
   - HTTP verification passed with status 200.
   - Recap: ok=4, changed=1, unreachable=0, failed=0.
5. Ran the same playbook again.
   - Recap: ok=4, changed=0, unreachable=0, failed=0.

## Conclusion
The playbook restored Apache after an intentional service stop.
The second run demonstrated idempotence for the tested configuration.

## Scope
Recovery requires running the playbook.
This test does not demonstrate continuous monitoring or automatic outage detection.
