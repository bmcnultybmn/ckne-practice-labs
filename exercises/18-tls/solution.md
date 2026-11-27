# Reference solution — learn the steps

**Memory aid: Certificate → Secret → Gateway → HTTPS.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 18
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Create a practice certificate

```bash
openssl req -x509 -nodes -newkey rsa:2048 -days 2 \
  -subj /CN=web.ckne.test \
  -addext subjectAltName=DNS:web.ckne.test \
  -keyout tls.key -out tls.crt
openssl x509 -in tls.crt -noout -subject -dates
```

## 2. Create the TLS Secret

```bash
k create secret tls web-tls --cert=tls.crt --key=tls.key
```

## 3. Configure HTTPS routing

Inspect the listener certificateRefs and HTTPRoute. Use the intended hostname and --cacert for trust testing.

```bash
cat gateway.yaml
k apply -f gateway.yaml
k get gateway,httproute,svc
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 18 --verbose
```

**Limitations:** The automated functional check uses -k for the self-signed cert; never use -k for production verification. Do not commit private keys.

The original automation remains in solve.sh; use `./lab.sh solve 18 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
