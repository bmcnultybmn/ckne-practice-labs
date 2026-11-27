# Reference solution — learn the steps

**Memory aid: Identity → mTLS → Authorize → Test.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 19
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Inspect identities and reference YAML

```bash
k get serviceaccounts
k get pods -o wide
cat auth.yaml
```

## 2. Create a local policy copy

Replace LAB_NAMESPACE with ckne-19. Check that STRICT mTLS and the allowed service account principal use the actual trust domain.

```bash
cp auth.yaml auth-local.yaml
nano auth-local.yaml
```

## 3. Apply and inspect

The denied request should return HTTP 403. Remove auth-local.yaml after practice.

```bash
k apply -f auth-local.yaml
k get peerauthentication,authorizationpolicy
k exec allowed -- curl -i --max-time 6 http://web
k exec denied -- curl -i --max-time 6 http://web
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 19 --verbose
```

**Limitations:** Requires sidecar mode and injection; ambient mode differs. Trust domain may vary.

The original automation remains in solve.sh; use `./lab.sh solve 19 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
