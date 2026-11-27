# Reference solution

From the lab directory, with the lab environment selected:

```bash
k patch deployment web --type=strategic -p '{"spec":{"template":{"spec":{"containers":[{"name":"nginx","readinessProbe":{"httpGet":{"path":"/","port":80}}}]}}}}'; ready web
```

Run the checker again after resources converge.
