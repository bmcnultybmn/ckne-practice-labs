# Reference solution

From the lab directory, with the lab environment selected:

```bash
k exec debug -- ip route > routes.txt
k exec debug -- sh -c 'timeout 10 tcpdump -l -nn -i any -c 6 tcp port 80 > /tmp/trace 2>&1 & p=$!; sleep 1; curl -fsS http://web >/dev/null; wait $p || true; cat /tmp/trace' > capture.txt
```

Run the checker again after resources converge.
Text checks confirm expected output patterns, not provenance; inspect capture manually. iptables inspection is a follow-up, not a scored task.
