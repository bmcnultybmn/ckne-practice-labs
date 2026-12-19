# Reference investigation

```bash
kubectl -n net-revision-19 get pods -o wide
kubectl -n net-revision-19 exec sender -- timeout 10 tcpdump -ni any 'tcp and port 80'
```

Identify destination Pod IP from SYN packets, then compare Pod IPs. Note that Service VIP or DNAT behavior can alter the addresses visible on particular capture interfaces. Use the actual observed destination and check Pod IPs. This exercise uses the Service name `receiver-2` in sender's script; try to solve from capture first.
