# Health-check detection and recovery test

Test date: December 6, 2026
Control node: web01
Managed server: web02

## Procedure and observed results
1. Intentionally stopped Apache on web02.
2. Ran healthcheck.yml against the remote inventory.
   - systemctl is-active httpd returned inactive with exit code 3.
   - The assertion reported: httpd is-active failed: inactive
   - Recap: ok=2, changed=0, unreachable=0, failed=1.
3. Ran webserver.yml against the remote inventory.
   - Recap: ok=8, changed=1, unreachable=0, failed=0.
4. Reran healthcheck.yml.
   - Recap: ok=10, changed=0, unreachable=0, failed=0.

## Conclusion
The health check detected the stopped Apache service without repairing it.
The configuration playbook restored the server to a state that passed
all health checks.

## Scope
The outage and all playbook runs were initiated manually.
This does not demonstrate continuous monitoring or automatic recovery.
The initial failed assertion stopped subsequent health-check tasks.
The final HTTP check ran against web02's loopback address.
