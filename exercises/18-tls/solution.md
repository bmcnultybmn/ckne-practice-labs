# Reference solution

From the lab directory, with the lab environment selected:

```bash
openssl req -x509 -nodes -newkey rsa:2048 -days 2 -subj /CN=web.ckne.test -addext subjectAltName=DNS:web.ckne.test -keyout tls.key -out tls.crt
k create secret tls web-tls --cert=tls.crt --key=tls.key
k apply -f gateway.yaml
```

Run the checker again after resources converge.
The functional check uses -k because the certificate is self-signed; manually test certificate trust with --cacert. Never use -k in a production verification check.
