# Reference solution

From the lab directory, with the lab environment selected:

```bash
echo 'Install the inference controller and endpoint picker first using the linked official quickstart.'
k apply -f pool.yaml
# Set gateway parent and endpoint picker reference to your installed controller.
k apply -f route.yaml
```

Run the checker again after resources converge.
ADVANCED / MANUAL PREREQUISITE: requires a compatible inference controller, its endpoint picker and an appropriate Gateway named inference in this namespace. The basic Cilium profile does not provide these. Mock HTTP backends are not real LLMs; functional model routing and optimization need separate manual verification. Templates are a starting point, not a complete one-click installation.
