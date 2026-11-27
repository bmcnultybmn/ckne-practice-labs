# Lab 12: Route inference traffic to a model pool

Environment: `inference` | Tutorial, not timed.

Create an InferencePool named models selecting the mock model-serving pods on port 8000; attach an HTTPRoute backendRef to this pool. Inspect Accepted status and send a model request through a compatible gateway.

## Completion checklist
- InferencePool selects models
- Pool targets port 8000
- Route references model pool
- Route accepted by compatible controller

Run `./lab.sh check 12` from the repository root.
ADVANCED / MANUAL PREREQUISITE: requires a compatible inference controller, its endpoint picker and an appropriate Gateway named inference in this namespace. The basic Cilium profile does not provide these. Mock HTTP backends are not real LLMs; functional model routing and optimization need separate manual verification. Templates are a starting point, not a complete one-click installation.
