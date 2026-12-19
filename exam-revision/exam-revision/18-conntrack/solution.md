# Reference investigation

Conntrack tables are scoped to network namespaces. Run the request loop and query **inside the same `probe` Pod**:

```bash
kubectl -n net-revision-18 exec probe -- sh -c 'for i in 1 2 3 4 5; do curl -fsS http://backend/ >/dev/null; done; conntrack -L -p tcp 2>/dev/null | tee /tmp/ckne18-conntrack.txt'
bash check.sh
```

Depending on kernel permissions, conntrack output can be unavailable (container netns capabilities). If so, inspect `/proc/net/nf_conntrack` availability or run in a differently privileged *disposable* lab environment. Output differs with NAT and CNI implementation. Read the original (first) and reply (second) tuples carefully.
